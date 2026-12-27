import Foundation

/// One message from or to a SVARA ring.
struct RingFrame: Equatable {
    var command: Int
    var packets = 1
    var packet = 1
    var payload: [UInt8] = []

    /// fe fc, then command, packets, packet and length, low byte first.
    private static let headerSize = 10

    var bytes: [UInt8] {
        [command, packets, packet, payload.count].reduce(into: [0xfe, 0xfc]) {
            $0 += [UInt8($1 & 0xff), UInt8($1 >> 8 & 0xff)]
        } + payload
    }

    init(command: Int, packets: Int = 1, packet: Int = 1, payload: [UInt8] = []) {
        self.command = command
        self.packets = packets
        self.packet = packet
        self.payload = payload
    }

    /// Null for anything that is not one whole message.
    init?(bytes: [UInt8]) {
        guard bytes.count >= Self.headerSize, bytes[0] == 0xfe, bytes[1] == 0xfc,
              bytes.count == Self.headerSize + bytes.number(8, 2) else { return nil }
        self.init(
            command: bytes.number(2, 2), packets: bytes.number(4, 2), packet: bytes.number(6, 2),
            payload: Array(bytes[Self.headerSize...]))
    }
}

extension Array where Element == UInt8 {
    /// An unsigned number, low byte first.
    func number(_ from: Int, _ size: Int) -> Int {
        (0..<size).reversed().reduce(0) { $0 << 8 | Int(self[from + $1]) }
    }
}

enum RingLinkError: Error {
    /// No answer, or no connection any more.
    case lost
    /// The ring does not know the command.
    case unsupported
    /// An answer that makes no sense.
    case malformed
    /// The ring keeps no recording.
    case nothing
    /// Another transfer is still going on.
    case busy
    case cancelled
}

/// The messages of some commands, in the order they came.
@MainActor
final class RingInbox {
    let commands: Set<Int>
    private var frames: [RingFrame] = []
    private var waiting: CheckedContinuation<RingFrame?, Never>?
    private var isClosed = false

    init(_ commands: Set<Int>) { self.commands = commands }

    func receive(_ frame: RingFrame) {
        guard commands.contains(frame.command), !isClosed else { return }
        if waiting == nil { frames.append(frame) } else { answer(frame) }
    }

    /// Whoever waits is told that nothing more will come.
    func close() {
        isClosed = true
        answer(nil)
    }

    func next(millis: Int) async throws -> RingFrame {
        if !frames.isEmpty { return frames.removeFirst() }
        if isClosed { throw RingLinkError.lost }
        let timer = Task { @MainActor [weak self] in
            try await Task.sleep(nanoseconds: UInt64(millis) * 1_000_000)
            self?.answer(nil)
        }
        defer { timer.cancel() }
        guard let frame = await withCheckedContinuation({ waiting = $0 }) else {
            throw RingLinkError.lost
        }
        return frame
    }

    private func answer(_ frame: RingFrame?) {
        let waiter = waiting
        waiting = nil
        waiter?.resume(returning: frame)
    }
}

/// Sends a ring messages and hands out its answers.
@MainActor
protocol RingLink: AnyObject {
    func open(_ inbox: RingInbox)
    func close(_ inbox: RingInbox)
    func write(_ frame: RingFrame) async throws
}

extension RingLink {
    /// The ring's answer to a command, which has the same number.
    func ask(_ command: Int, _ payload: [UInt8] = [], millis: Int = 5_000) async throws -> [UInt8] {
        let inbox = RingInbox([command])
        open(inbox)
        defer { close(inbox) }
        try await write(RingFrame(command: command, payload: payload))
        return try await inbox.next(millis: millis).payload
    }
}

/// History of rings that keep sleep, vitals and activity apart, each with its own
/// command, instead of the one command the ring SDK knows. Reading removes
/// nothing from the ring. The same as SlotHistory.kt on Android.
@MainActor
struct SlotHistory {
    let link: RingLink
    var timeoutMillis = 5_000

    private enum Kind: Int, CaseIterable {
        case sleep = 0x22, vitals = 0x24, activity = 0x21

        /// The answer for a day without records.
        var nothing: Int {
            switch self {
            case .sleep: return 0x2b
            case .vitals: return 0x2d
            case .activity: return 0x2a
            }
        }

        var recordSize: Int {
            switch self {
            case .sleep: return 8
            case .vitals: return 14
            case .activity: return 16
            }
        }
    }

    private static let slotSeconds = 300

    /// The ring stamps a record with the last second of its five minutes, such as
    /// 01:04:59. Everything else here goes by the start, 01:00:00.
    static func slotStart(_ end: Int) -> Int { (end - 1) / slotSeconds * slotSeconds }

    /// Today and the days before it, one map per five minutes, oldest first.
    /// "sleep" is there only if the ring kept a sleep record.
    func read(days: Int) async throws -> [[String: Int]] {
        var slots: [Int: [String: Int]] = [:]
        for day in 0..<days {
            for kind in Kind.allCases {
                let bytes = try await readDay(kind, day)
                let records = stride(from: 0, to: bytes.count, by: kind.recordSize)
                    .map { Array(bytes[$0..<$0 + kind.recordSize]) }
                    .filter { $0.number(0, 6) > 0 }
                    .sorted { $0.number(0, 6) < $1.number(0, 6) }
                for record in records {
                    let start = Self.slotStart(record.number(0, 6))
                    slots[start, default: ["t": start]].merge(values(kind, record)) { $1 }
                }
            }
        }
        return slots.sorted { $0.key < $1.key }.map(\.value)
    }

    private func values(_ kind: Kind, _ record: [UInt8]) -> [String: Int] {
        switch kind {
        // Byte 7 is how much the wearer moved.
        case .sleep: return ["sleep": record.number(6, 1)]
        // Bytes 8 and 9 look like a temperature but never change. Byte 12 has no
        // known meaning. Byte 13 is a quarter of the heart rate, not a reading.
        case .vitals:
            return [
                "hr": record.number(6, 1), "spo2": record.number(7, 1),
                "hrv": record.number(10, 1), "stress": record.number(11, 1),
            ]
        // Running totals for the day. Bytes 6 and 7 are the seconds covered.
        case .activity:
            return [
                "steps": record.number(8, 4), "calories": record.number(12, 2),
                "distance": record.number(14, 2),
            ]
        }
    }

    private func readDay(_ kind: Kind, _ day: Int) async throws -> [UInt8] {
        let inbox = RingInbox([kind.rawValue, kind.nothing])
        link.open(inbox)
        defer { link.close(inbox) }
        let request = [UInt8(day)]
        try await link.write(RingFrame(command: kind.rawValue, payload: request))
        var packets: [Int: [UInt8]] = [:]
        var expected = 0
        repeat {
            let frame = try await inbox.next(millis: timeoutMillis)
            if frame.command == kind.nothing { return [] }
            // What a ring does with a command it does not know.
            if frame.packets == 1 && frame.payload == request { throw RingLinkError.unsupported }
            if expected == 0 { expected = frame.packets }
            let isWhole = !frame.payload.isEmpty && frame.payload.count % kind.recordSize == 0
            guard isWhole, frame.packets == expected, (1...max(expected, 1)).contains(frame.packet),
                  packets.updateValue(frame.payload, forKey: frame.packet) == nil
            else { throw RingLinkError.malformed }
        } while packets.count < expected
        return packets.sorted { $0.key < $1.key }.flatMap(\.value)
    }
}

/// Receives the oldest recording of a ring whose feature list keeps the ring SDK
/// from asking for it. The ring deletes it only when it is told to at the end.
@MainActor
final class RecordingTransfer {
    /// 20 ms of sound: 16 kHz, mono, Opus.
    static let audioBytes = 40
    static let samples = 320
    private static let timeBytes = 6

    struct Received: Equatable {
        var frames = 0
        // The times in the first and the last packet. The first is the start by
        // the ring's clock; from there it counts packets, not seconds.
        var firstSeconds = 0
        var lastSeconds = 0

        /// Tells one recording on the ring from another. The same on Android.
        var id: String { "\(firstSeconds)-\(lastSeconds)-\(frames)" }
    }

    private enum Command {
        static let audio = 0x34, nothing = 0x35, complete = 0x36, stop = 0x40
    }

    private let link: RingLink
    private let timeoutMillis: Int
    private let pauseMillis: Int
    private let inbox = RingInbox([Command.audio, Command.nothing, Command.complete])
    private var isCancelled = false

    init(link: RingLink, timeoutMillis: Int = 30_000, pauseMillis: Int = 500) {
        self.link = link
        self.timeoutMillis = timeoutMillis
        self.pauseMillis = pauseMillis
    }

    func cancel() {
        isCancelled = true
        inbox.close()
    }

    /// `audio` gets every packet of sound in order. `mayDelete` is asked once all
    /// of it is there. Returns whether the ring deleted its copy.
    func run(
        progress: (_ received: Int, _ total: Int) -> Void = { _, _ in },
        audio: ([UInt8]) throws -> Void,
        mayDelete: (Received) throws -> Bool
    ) async throws -> Bool {
        link.open(inbox)
        defer { link.close(inbox) }
        do {
            let (received, end) = try await receive(progress: progress, audio: audio)
            guard try mayDelete(received) else {
                await stop()
                return false
            }
            _ = try? await link.write(RingFrame(command: Command.complete, payload: end))
            await stop()
            return await hasFewer(than: end.number(0, 2))
        } catch RingLinkError.nothing {
            throw RingLinkError.nothing
        } catch RingLinkError.unsupported {
            throw RingLinkError.unsupported
        } catch {
            await stop()
            throw isCancelled ? RingLinkError.cancelled : error
        }
    }

    /// The ring does not answer when it is told to delete, but it then counts one
    /// recording less than at the end of the transfer.
    private func hasFewer(than count: Int) async -> Bool {
        for attempt in 0..<4 {
            if attempt > 0 { try? await Task.sleep(nanoseconds: UInt64(pauseMillis) * 1_000_000) }
            guard let left = try? await countRecordings(link) else { return false }
            if left < count { return true }
        }
        return false
    }

    /// The ring then sends no more of it. It keeps what it was not told to delete.
    private func stop() async { _ = try? await link.ask(Command.stop) }

    private func receive(
        progress: (Int, Int) -> Void, audio: ([UInt8]) throws -> Void
    ) async throws -> (Received, end: [UInt8]) {
        var received = Received()
        var packets = 0
        var total = 0
        if isCancelled { throw RingLinkError.cancelled }
        try await link.write(RingFrame(command: Command.audio))
        while true {
            let frame = try await inbox.next(millis: timeoutMillis)
            if isCancelled { throw RingLinkError.cancelled }
            switch frame.command {
            case Command.nothing: throw RingLinkError.nothing
            case Command.complete:
                guard total > 0, packets == total, frame.payload.count == 2 else {
                    throw RingLinkError.malformed
                }
                return (received, frame.payload)
            default:
                // What a ring does with a command it does not know.
                if total == 0, frame.payload.isEmpty { throw RingLinkError.unsupported }
                if total == 0 { total = frame.packets }
                let sound = frame.payload.dropFirst(Self.timeBytes)
                guard frame.packets == total, frame.packet == packets + 1, packets < total,
                      !sound.isEmpty, sound.count % Self.audioBytes == 0
                else { throw RingLinkError.malformed }
                packets += 1
                received.lastSeconds = frame.payload.number(0, Self.timeBytes)
                if packets == 1 { received.firstSeconds = received.lastSeconds }
                for start in stride(from: sound.startIndex, to: sound.endIndex, by: Self.audioBytes) {
                    try audio(Array(sound[start..<start + Self.audioBytes]))
                    received.frames += 1
                }
                progress(packets, total)
            }
        }
    }
}

/// How many recordings the ring keeps, and whether it is making one.
@MainActor
func readRecordings(_ link: RingLink) async throws -> (count: Int, isRecording: Bool) {
    let state = try await link.ask(0x2f)
    guard state.count == 2 else { throw RingLinkError.malformed }
    return (try await countRecordings(link), state[0] & 0x10 != 0)
}

@MainActor
private func countRecordings(_ link: RingLink) async throws -> Int {
    let count = try await link.ask(0x3d)
    guard count.count == 2 else { throw RingLinkError.malformed }
    return count.number(0, 2)
}

/// Ends the recording the ring is making. False if it makes none.
@MainActor
func endRecording(_ link: RingLink) async throws -> Bool {
    guard try await readRecordings(link).isRecording else { return false }
    _ = try await link.ask(0x3f)
    return true
}

/// The commands for readings and the schedule, for rings whose feature list keeps
/// the ring SDK from sending them. The ring's own numbers.
enum RingReading: String, CaseIterable {
    case heartRate, bloodOxygen

    var start: RingFrame {
        switch self {
        case .heartRate: return RingFrame(command: 0x07)
        case .bloodOxygen: return RingFrame(command: 0x17, payload: [1])
        }
    }

    var stop: RingFrame {
        switch self {
        case .heartRate: return RingFrame(command: 0x08)
        case .bloodOxygen: return RingFrame(command: 0x17, payload: [0])
        }
    }

    private var value: Int { self == .heartRate ? 0x0b : 0x18 }
    private var finished: Int { self == .heartRate ? 0x11 : 0x19 }

    enum Event: Equatable {
        case value(RingReading, Int, deviceSeconds: Int)
        case finished(RingReading)
    }

    /// What a message says about a reading, whoever started it: the app, or the
    /// ring on its schedule.
    static func event(_ frame: RingFrame) -> Event? {
        for kind in allCases {
            if frame.command == kind.finished { return .finished(kind) }
            if frame.command == kind.value, frame.payload.count >= 7 {
                return .value(kind, frame.payload.number(6, 1), deviceSeconds: frame.payload.number(0, 6))
            }
        }
        return nil
    }
}

/// Today's running totals.
@MainActor
func readActivity(_ link: RingLink) async throws -> [String: Int] {
    let payload = try await link.ask(0x1d)
    guard payload.count >= 14 else { throw RingLinkError.malformed }
    return [
        "t": payload.number(0, 6), "steps": payload.number(6, 4),
        "calories": payload.number(10, 2), "distance": payload.number(12, 2),
    ]
}

/// Sets the ring's schedule for the whole day, and returns what it stored.
@MainActor
func setSchedule(
    _ link: RingLink, metric: String, enabled: Bool, interval: Int
) async throws -> (enabled: Bool, interval: Int) {
    let commands = ["heartRate": 0x1e, "bloodOxygen": 0x1f, "temperature": 0x20]
    guard let command = commands[metric] else { throw RingLinkError.unsupported }
    let payload = try await link.ask(
        command, [0, 0, 23, 59, enabled ? 1 : 0, UInt8(clamping: interval)])
    guard payload.count >= 6 else { throw RingLinkError.malformed }
    return (payload[4] != 0, Int(payload[5]))
}
