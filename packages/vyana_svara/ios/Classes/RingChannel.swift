import CoreBluetooth
import Foundation

/// A second way to the ring that the ring SDK is connected to, for commands which
/// that SDK does not send. iOS shares one Bluetooth connection between both.
///
/// It must be closed when the SDK disconnects: iOS keeps the ring connected as
/// long as anyone in the app wants it.
@MainActor
final class RingChannel: NSObject, RingLink {
    fileprivate static let service = CBUUID(string: "56FF")
    private static let toRing = CBUUID(string: "33F3")
    private static let fromRing = CBUUID(string: "33F4")

    /// Every message, also those nobody waits for.
    var onFrame: ((RingFrame) -> Void)?

    private let id: UUID
    private var central: CBCentralManager?
    private var peripheral: CBPeripheral?
    private var writable: CBCharacteristic?
    private var inboxes: [RingInbox] = []
    private(set) var isReady = false
    private var isClosed = false

    // Each is answered once, by Bluetooth or by the end of its time.
    private var opening: Waiter?
    private var writing: Waiter?
    // One write at a time.
    private var lastWrite: Task<Void, Error>?

    init(id: UUID) { self.id = id }

    /// Returns when messages can be sent. Does nothing if they already can.
    func start(millis: Int = 10_000) async throws {
        if isClosed { throw RingLinkError.lost }
        if isReady { return }
        if let opening {
            try await opening.wait()
            return
        }
        ringLog("channel: asked for")
        let waiter = Waiter(millis: millis)
        opening = waiter
        defer { opening = nil }
        if let central {
            if central.state == .poweredOn { connect() }
        } else {
            central = CBCentralManager(
                delegate: self, queue: .main, options: [CBCentralManagerOptionShowPowerAlertKey: false])
        }
        do {
            try await waiter.wait()
        } catch {
            ringLog("channel: not opened, Bluetooth state \(central?.state.rawValue ?? -1), ring state \(peripheral?.state.rawValue ?? -1)")
            throw error
        }
    }

    func close() {
        if isClosed { return }
        ringLog("channel: closed by the SDK")
        isClosed = true
        lost()
        if let central, let peripheral, central.state == .poweredOn {
            central.cancelPeripheralConnection(peripheral)
        }
        peripheral?.delegate = nil
        central?.delegate = nil
        peripheral = nil
        central = nil
        onFrame = nil
    }

    private func connect() {
        guard !isClosed, let central else { return }
        guard let found = central.retrievePeripherals(withIdentifiers: [id]).first else {
            ringLog("channel: iOS does not know the ring")
            opening?.finish(.failure(RingLinkError.lost))
            return
        }
        ringLog("channel: connecting, ring state \(found.state.rawValue)")
        peripheral = found
        found.delegate = self
        central.connect(found)
    }

    private func lost() {
        isReady = false
        writable = nil
        opening?.finish(.failure(RingLinkError.lost))
        writing?.finish(.failure(RingLinkError.lost))
        for inbox in inboxes { inbox.close() }
        inboxes = []
    }

    // MARK: Messages

    func open(_ inbox: RingInbox) { inboxes.append(inbox) }

    func close(_ inbox: RingInbox) {
        inboxes.removeAll { $0 === inbox }
        inbox.close()
    }

    func write(_ frame: RingFrame) async throws {
        let previous = lastWrite
        let task = Task { @MainActor in
            _ = try? await previous?.value
            guard isReady, let peripheral, let writable else { throw RingLinkError.lost }
            let waiter = Waiter(millis: 5_000)
            writing = waiter
            defer { writing = nil }
            ringLog("sent \(logged(frame.command)), \(frame.payload.count) bytes")
            peripheral.writeValue(Data(frame.bytes), for: writable, type: .withResponse)
            do {
                try await waiter.wait()
            } catch {
                ringLog("sending \(logged(frame.command)) failed")
                throw error
            }
        }
        lastWrite = task
        try await task.value
    }

    private func received(_ data: Data) {
        guard let frame = RingFrame(bytes: [UInt8](data)) else {
            ringLog("got \(data.count) bytes that are no message")
            return
        }
        let isAwaited = inboxes.contains { $0.commands.contains(frame.command) }
        ringLog("got \(logged(frame.command)) \(frame.packet)/\(frame.packets), \(frame.payload.count) bytes"
            + (isAwaited ? "" : ", not asked for"))
        for inbox in inboxes { inbox.receive(frame) }
        onFrame?(frame)
    }
}

// Both are called on the main queue, as asked for in start().
extension RingChannel: CBCentralManagerDelegate {
    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        MainActor.assumeIsolated {
            ringLog("channel: Bluetooth state \(central.state.rawValue)")
            switch central.state {
            case .poweredOn: if opening != nil { connect() }
            case .unknown, .resetting: break
            default: lost()
            }
        }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        MainActor.assumeIsolated {
            ringLog("channel: connected")
            if !isClosed { peripheral.discoverServices([Self.service]) }
        }
    }

    nonisolated func centralManager(
        _ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?
    ) {
        MainActor.assumeIsolated {
            ringLog("channel: connecting failed, \(logged(error))")
            lost()
        }
    }

    nonisolated func centralManager(
        _ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?
    ) {
        MainActor.assumeIsolated {
            ringLog("channel: disconnected, \(logged(error))")
            lost()
        }
    }
}

extension RingChannel: CBPeripheralDelegate {
    nonisolated func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        MainActor.assumeIsolated {
            ringLog("channel: \(peripheral.services?.count ?? 0) services, \(logged(error))")
            guard let service = peripheral.services?.first(where: { $0.uuid == Self.service }) else {
                opening?.finish(.failure(RingLinkError.unsupported))
                return
            }
            peripheral.discoverCharacteristics([Self.toRing, Self.fromRing], for: service)
        }
    }

    nonisolated func peripheral(
        _ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?
    ) {
        MainActor.assumeIsolated {
            writable = service.characteristics?.first { $0.uuid == Self.toRing }
            guard writable != nil,
                  let answers = service.characteristics?.first(where: { $0.uuid == Self.fromRing })
            else {
                opening?.finish(.failure(RingLinkError.unsupported))
                return
            }
            peripheral.setNotifyValue(true, for: answers)
        }
    }

    nonisolated func peripheral(
        _ peripheral: CBPeripheral, didUpdateNotificationStateFor characteristic: CBCharacteristic, error: Error?
    ) {
        MainActor.assumeIsolated {
            guard characteristic.uuid == Self.fromRing else { return }
            isReady = characteristic.isNotifying && writable != nil
            ringLog("channel: \(isReady ? "ready" : "not ready"), \(logged(error)), "
                + "\(peripheral.maximumWriteValueLength(for: .withoutResponse)) bytes at a time")
            opening?.finish(isReady ? .success(()) : .failure(RingLinkError.lost))
        }
    }

    nonisolated func peripheral(
        _ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?
    ) {
        // A copy now: the value changes with the next message.
        guard error == nil, let data = characteristic.value else { return }
        MainActor.assumeIsolated {
            if characteristic.uuid == Self.fromRing { received(data) }
        }
    }

    nonisolated func peripheral(
        _ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?
    ) {
        MainActor.assumeIsolated {
            if error != nil { ringLog("channel: write refused, \(logged(error))") }
            writing?.finish(error == nil ? .success(()) : .failure(RingLinkError.lost))
        }
    }
}

/// Whether the iPhone stays connected to a ring after this app let go of it. The
/// ring is then in the iPhone's Bluetooth settings, or another app uses it.
@MainActor
func staysConnected(_ id: UUID, millis: Int = 5_000) async -> Bool {
    let central = CBCentralManager(
        delegate: nil, queue: .main, options: [CBCentralManagerOptionShowPowerAlertKey: false])
    let end = Date().addingTimeInterval(Double(millis) / 1000)
    // iOS takes a moment to tell the state, and to end a connection.
    while Date() < end {
        do { try await Task.sleep(nanoseconds: 250_000_000) } catch { return false }
        switch central.state {
        case .unknown, .resetting: continue
        case .poweredOn:
            let connected = central.retrieveConnectedPeripherals(withServices: [RingChannel.service])
            if !connected.contains(where: { $0.identifier == id }) { return false }
        default: return false
        }
    }
    return central.state == .poweredOn
}

/// Something that ends once, for any number of waiting calls.
@MainActor
private final class Waiter {
    private var result: Result<Void, Error>?
    private var waiting: [CheckedContinuation<Void, Error>] = []
    private var timer: Task<Void, Error>?

    init(millis: Int) {
        timer = Task { @MainActor [weak self] in
            try await Task.sleep(nanoseconds: UInt64(millis) * 1_000_000)
            self?.finish(.failure(RingLinkError.lost))
        }
    }

    func finish(_ result: Result<Void, Error>) {
        if self.result != nil { return }
        self.result = result
        timer?.cancel()
        for continuation in waiting { continuation.resume(with: result) }
        waiting = []
    }

    func wait() async throws {
        if let result { return try result.get() }
        try await withCheckedThrowingContinuation { waiting.append($0) }
    }
}
