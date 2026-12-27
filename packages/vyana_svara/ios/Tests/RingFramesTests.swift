// Not part of the pod. Run on a Mac, in this folder's parent:
//   swiftc -parse-as-library Classes/RingFrames.swift Tests/RingFramesTests.swift -o /tmp/ring-tests && /tmp/ring-tests
import Foundation

/// Answers like a ring: a list of messages for each request, by command and payload.
@MainActor
final class FakeRing: RingLink {
    var answers: [[UInt8]: [RingFrame]] = [:]
    var asked: [RingFrame] = []
    private(set) var inboxes: [RingInbox] = []
    /// Called before each answer, to change it.
    var beforeAnswer: (RingFrame) -> Void = { _ in }

    func open(_ inbox: RingInbox) { inboxes.append(inbox) }
    func close(_ inbox: RingInbox) { inboxes.removeAll { $0 === inbox } }

    func write(_ frame: RingFrame) async throws {
        asked.append(frame)
        beforeAnswer(frame)
        // A ring sends back what it does not know.
        for answer in answers[key(frame.command, frame.payload)] ?? [frame] {
            for inbox in inboxes { inbox.receive(answer) }
        }
    }

    func key(_ command: Int, _ payload: [UInt8]) -> [UInt8] { [UInt8(command)] + payload }

    func answer(_ command: Int, _ payload: [UInt8] = [], with frames: [RingFrame]) {
        answers[key(command, payload)] = frames
    }

    /// Days without records, except those set afterwards.
    func emptyDays(_ days: Int) {
        for day in 0..<UInt8(days) {
            for (command, nothing) in [(0x22, 0x2b), (0x24, 0x2d), (0x21, 0x2a)] {
                answer(command, [day], with: [RingFrame(command: nothing, payload: number(1_000, 6))])
            }
        }
    }
}

func number(_ value: Int, _ size: Int) -> [UInt8] { (0..<size).map { UInt8(value >> (8 * $0) & 0xff) } }

let slot = 1_800_000_000 // a multiple of 300
func sleep(_ start: Int, _ stage: UInt8) -> [UInt8] { number(start + 299, 6) + [stage, 7] }
func vitals(_ start: Int) -> [UInt8] { number(start + 299, 6) + [64, 98, 0x36, 1, 24, 5, 3, 16] }
func activity(_ start: Int, _ steps: Int) -> [UInt8] {
    number(start + 299, 6) + number(300, 2) + number(steps, 4) + number(12, 2) + number(280, 2)
}

@main
@MainActor
struct RingFramesTests {
    static var failures = 0

    static func expect(_ isTrue: Bool, _ what: String, line: Int = #line) {
        if isTrue { return }
        failures += 1
        print("line \(line): \(what)")
    }

    static func error(_ action: () async throws -> Void) async -> RingLinkError? {
        do { try await action() } catch { return error as? RingLinkError }
        return nil
    }

    static func main() async throws {
        try await frames()
        try await history()
        try await historyErrors()
        try await inbox()
        try await readings()
        try await recordings()
        try await recordingErrors()
        print(failures == 0 ? "All tests passed" : "\(failures) failed")
        exit(failures == 0 ? 0 : 1)
    }

    /// Sound of `frames` times 20 ms, with the ring's time.
    static func sound(_ packet: Int, of packets: Int, at seconds: Int, frames: Int = 2) -> RingFrame {
        RingFrame(
            command: 0x34, packets: packets, packet: packet,
            payload: number(seconds, 6) + (0..<frames * 40).map { UInt8($0 / 40 + packet) })
    }

    static let done = RingFrame(command: 0x36, payload: [2, 0])

    static func recordings() async throws {
        let ring = FakeRing()
        ring.answer(0x34, with: [sound(1, of: 2, at: slot), sound(2, of: 2, at: slot + 1, frames: 1), done])
        var heard: [[UInt8]] = []
        var steps: [Int] = []
        var received = RecordingTransfer.Received()
        let kept = try await RecordingTransfer(link: ring).run(
            progress: { steps += [$0, $1] }, audio: { heard.append($0) },
            mayDelete: { received = $0; return false })
        expect(!kept, "says it deleted a recording that was to stay")
        expect(heard.map(\.count) == [40, 40, 40] && heard.map { $0[0] } == [1, 2, 2], "sound in the wrong order")
        expect(steps == [1, 2, 2, 2], "progress")
        expect(received.id == "\(slot)-\(slot + 1)-3", "the recording's id")
        expect(ring.asked.map(\.command) == [0x34, 0x40], "keeping it must send no confirmation")
        expect(ring.inboxes.isEmpty, "inbox left open")

        // The ring deletes without an answer. Its count tells.
        func delete() async throws -> Bool {
            ring.asked = []
            return try await RecordingTransfer(link: ring, pauseMillis: 1)
                .run(audio: { _ in }, mayDelete: { _ in true })
        }
        ring.answer(0x36, [2, 0], with: [])
        ring.answer(0x3d, with: [RingFrame(command: 0x3d, payload: [1, 0])])
        let deleted = try await delete()
        expect(deleted, "a deleted recording was not noticed")
        expect(ring.asked.map(\.command) == [0x34, 0x36, 0x40, 0x3d] && ring.asked[1].payload == [2, 0], "deleting")

        ring.answer(0x3d, with: [RingFrame(command: 0x3d, payload: [2, 0])])
        let stayed = try await delete()
        expect(!stayed && ring.asked.filter { $0.command == 0x3d }.count == 4, "the count did not go down")

        ring.beforeAnswer = { [unowned ring] _ in
            if ring.asked.filter({ $0.command == 0x3d }).count == 3 {
                ring.answer(0x3d, with: [RingFrame(command: 0x3d, payload: [1, 0])])
            }
        }
        let late = try await delete()
        expect(late, "the count went down a moment later")
        ring.beforeAnswer = { _ in }

        ring.answer(0x3d, with: [RingFrame(command: 0x3d)])
        let unsure = try await delete()
        expect(!unsure, "no count, so nothing is known")

        ring.answer(0x2f, with: [RingFrame(command: 0x2f, payload: [0x50, 0])])
        ring.answer(0x3d, with: [RingFrame(command: 0x3d, payload: [3, 1])])
        let state = try await readRecordings(ring)
        expect(state.count == 259 && state.isRecording, "count and state")
        let ended = try await endRecording(ring)
        expect(ended && ring.asked.last?.command == 0x3f, "the recording was not ended")
        ring.asked = []
        ring.answer(0x2f, with: [RingFrame(command: 0x2f, payload: [0x40, 0])])
        let endedNothing = try await endRecording(ring)
        expect(!endedNothing && !ring.asked.contains { $0.command == 0x3f }, "stop sent without a recording")
    }

    static func recordingErrors() async throws {
        struct Full: Error {}
        let ring = FakeRing()
        func run(_ frames: [RingFrame]) async -> RingLinkError? {
            ring.asked = []
            ring.answer(0x34, with: frames)
            return await error {
                _ = try await RecordingTransfer(link: ring, timeoutMillis: 50)
                    .run(audio: { _ in }, mayDelete: { _ in true })
            }
        }
        let wrong: [(String, [RingFrame])] = [
            ("a missing packet", [sound(1, of: 3, at: slot), sound(3, of: 3, at: slot), done]),
            ("an early end", [sound(1, of: 2, at: slot), done]),
            ("a repeated packet", [sound(1, of: 2, at: slot), sound(1, of: 2, at: slot), done]),
            ("another length", [sound(1, of: 2, at: slot), sound(2, of: 3, at: slot), done]),
            ("half a frame", [RingFrame(command: 0x34, payload: number(slot, 6) + [1, 2, 3])]),
            ("only an end", [done]),
        ]
        for (name, frames) in wrong {
            let failure = await run(frames)
            expect(failure == .malformed, name)
            expect(!ring.asked.contains { $0.command == 0x36 }, "\(name): would delete the recording")
            expect(ring.asked.last?.command == 0x40, "\(name): transfer not stopped")
        }
        let silence = await run([sound(1, of: 2, at: slot)])
        expect(silence == .lost && !ring.asked.contains { $0.command == 0x36 }, "the ring fell silent")
        let nothing = await run([RingFrame(command: 0x35)])
        expect(nothing == .nothing && ring.asked.count == 1, "no recording")
        let unknown = await run([RingFrame(command: 0x34)])
        expect(unknown == .unsupported, "an echo is no recording")

        // A file that could not be saved: the ring must keep its copy.
        ring.asked = []
        ring.answer(0x34, with: [sound(1, of: 1, at: slot), done])
        do {
            _ = try await RecordingTransfer(link: ring).run(audio: { _ in }, mayDelete: { _ in throw Full() })
            expect(false, "the error got lost")
        } catch { expect(error is Full, "another error") }
        expect(ring.asked.map(\.command) == [0x34, 0x40], "not saved, but confirmed")

        ring.asked = []
        ring.answer(0x34, with: [sound(1, of: 9, at: slot)])
        let transfer = RecordingTransfer(link: ring)
        let cancelled = await error {
            _ = try await transfer.run(audio: { _ in transfer.cancel() }, mayDelete: { _ in true })
        }
        expect(cancelled == .cancelled && ring.asked.map(\.command) == [0x34, 0x40], "cancelling")
    }

    static func frames() async throws {
        let request = RingFrame(command: 0x22, payload: [2])
        expect(request.bytes == [0xfe, 0xfc, 0x22, 0, 1, 0, 1, 0, 1, 0, 2], "the bytes of a request")
        expect(RingFrame(bytes: request.bytes) == request, "read back")
        expect(RingFrame(bytes: Array(request.bytes.dropLast())) == nil, "a message that is cut off")
        expect(RingFrame(bytes: request.bytes + [0]) == nil, "a message that is too long")
        expect(RingFrame(bytes: [0xfe]) == nil, "too short for a message")
        let large = RingFrame(command: 0x1234, packets: 300, packet: 299, payload: Array(repeating: 9, count: 260))
        expect(RingFrame(bytes: large.bytes) == large, "numbers over one byte")
    }

    static func history() async throws {
        let ring = FakeRing()
        ring.emptyDays(2)
        // Two packets, the second one first, and a record without a time.
        ring.answer(0x22, [0], with: [
            RingFrame(command: 0x22, packets: 2, packet: 2, payload: sleep(slot + 300, 4)),
            RingFrame(command: 0x22, packets: 2, packet: 1, payload: sleep(slot, 3) + number(0, 8)),
        ])
        ring.answer(0x24, [0], with: [RingFrame(command: 0x24, payload: vitals(slot))])
        ring.answer(0x21, [1], with: [RingFrame(command: 0x21, payload: activity(slot - 86_400, 400))])
        let records = try await SlotHistory(link: ring).read(days: 2)
        expect(records == [
            ["t": slot - 86_400, "steps": 400, "calories": 12, "distance": 280],
            ["t": slot, "sleep": 3, "hr": 64, "spo2": 98, "hrv": 24, "stress": 5],
            ["t": slot + 300, "sleep": 4],
        ], "the kinds are merged by time: \(records)")
        expect(ring.asked.map(\.command) == [0x22, 0x24, 0x21, 0x22, 0x24, 0x21], "one request each")
        expect(ring.inboxes.isEmpty, "nobody listens any more")

        ring.emptyDays(1)
        let none = try await SlotHistory(link: ring).read(days: 1)
        expect(none.isEmpty, "a ring without records")
        expect(SlotHistory.slotStart(slot + 299) == slot && SlotHistory.slotStart(slot + 300) == slot,
               "the start of a record")
    }

    static func historyErrors() async throws {
        let ring = FakeRing()
        let read = { _ = try await SlotHistory(link: ring, timeoutMillis: 50).read(days: 1) }
        await expect(error(read) == .unsupported, "a request that comes back")
        ring.emptyDays(1)
        ring.answer(0x22, [0], with: [RingFrame(command: 0x22, packets: 2, packet: 1, payload: sleep(slot, 3))])
        await expect(error(read) == .lost, "a packet that is missing")
        ring.answer(0x22, [0], with: [RingFrame(command: 0x22, payload: [1, 2, 3])])
        await expect(error(read) == .malformed, "a record that is cut off")
        let first = RingFrame(command: 0x22, packets: 2, packet: 1, payload: sleep(slot, 3))
        ring.answer(0x22, [0], with: [first, first])
        await expect(error(read) == .malformed, "the same packet twice")
        ring.answer(0x22, [0], with: [RingFrame(command: 0x22, packets: 1, packet: 7, payload: sleep(slot, 3))])
        await expect(error(read) == .malformed, "a packet number that cannot be")
        expect(ring.inboxes.isEmpty, "nobody listens after an error")
    }

    static func inbox() async throws {
        let inbox = RingInbox([7])
        inbox.receive(RingFrame(command: 8))
        inbox.receive(RingFrame(command: 7, payload: [1]))
        Task { @MainActor in inbox.receive(RingFrame(command: 7, payload: [2])) }
        let first = try await inbox.next(millis: 1_000)
        let second = try await inbox.next(millis: 1_000)
        expect([first.payload, second.payload] == [[1], [2]], "in order, only its own")
        await expect(error { _ = try await inbox.next(millis: 20) } == .lost, "nothing comes")
        Task { @MainActor in inbox.close() }
        let start = Date()
        await expect(error { _ = try await inbox.next(millis: 5_000) } == .lost, "closed while waiting")
        await expect(error { _ = try await inbox.next(millis: 5_000) } == .lost, "closed before")
        expect(Date().timeIntervalSince(start) < 1, "closing does not wait")
    }

    static func readings() async throws {
        expect(RingReading.event(RingFrame(command: 0x0b, payload: number(slot, 6) + [61]))
            == .value(.heartRate, 61, deviceSeconds: slot), "heart rate")
        expect(RingReading.event(RingFrame(command: 0x18, payload: number(slot, 6) + [98]))
            == .value(.bloodOxygen, 98, deviceSeconds: slot), "blood oxygen")
        expect(RingReading.event(RingFrame(command: 0x11)) == .finished(.heartRate), "heart rate ends")
        expect(RingReading.event(RingFrame(command: 0x19)) == .finished(.bloodOxygen), "blood oxygen ends")
        expect(RingReading.event(RingFrame(command: 0x0b, payload: [1])) == nil, "cut off")
        expect(RingReading.event(RingFrame(command: 0x07)) == nil, "the answer to a start is no reading")

        let ring = FakeRing()
        ring.answer(0x1d, with: [RingFrame(
            command: 0x1d, payload: number(slot, 6) + number(70_000, 4) + number(97, 2) + number(2780, 2))])
        let today = try await readActivity(ring)
        expect(today == ["t": slot, "steps": 70_000, "calories": 97, "distance": 2780], "today's totals")
        ring.answers = [:]
        await expect(error { _ = try await readActivity(ring) } == .malformed, "an echo is no total")

        let stored = try await setSchedule(ring, metric: "bloodOxygen", enabled: true, interval: 60)
        expect(stored == (true, 60), "the schedule the ring stored")
        expect(ring.asked.last == RingFrame(command: 0x1f, payload: [0, 0, 23, 59, 1, 60]), "the whole day")
        let off = try await setSchedule(ring, metric: "temperature", enabled: false, interval: 60)
        expect(off == (false, 60), "switched off")
        await expect(
            error { _ = try await setSchedule(ring, metric: "stress", enabled: true, interval: 60) }
                == .unsupported, "no such schedule")
    }
}
