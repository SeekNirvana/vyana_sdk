import Foundation
import JyBleSdk

typealias Values = [String: Any?]

/// The numbers of BluetoothState in vyana_sdk.
enum ConnectionCode: Int {
    case off = 0, on, connected, connectFailed, disconnected
}

/// One life of the ring SDK. It exists only while SVARA rings are in use.
@MainActor
final class SvaraClient {
    private let client = JyRingClient()
    private let emit: @MainActor (Values) -> Void
    private let hold: HoldToTalk

    // Raw audio the ring SDK insists on writing. Never handed out.
    private let rawFolder = FileManager.default.temporaryDirectory
        .appendingPathComponent("vyana_svara", isDirectory: true)

    private var listening: Task<Void, Never>?
    private var isClosed = false

    init(emit: @escaping @MainActor (Values) -> Void) {
        self.emit = emit
        try? FileManager.default.removeItem(at: rawFolder)
        try? FileManager.default.createDirectory(at: rawFolder, withIntermediateDirectories: true)
        let ring = client
        hold = HoldToTalk(rawFolder: rawFolder, makeDecoder: { try ring.makeRecordingAudioDecoder() }) { event in
            onMain { emit(event) }
        }
        let hold = hold
        try? client.setRingMicSessionFactory { request in hold.session(for: request) }
        let events = client.makeEventStream()
        listening = Task { [weak self] in
            for await event in events { self?.handle(event) }
        }
    }

    func close() async {
        isClosed = true
        hold.disarm()
        closeChannel()
        // The disconnect gets a moment to reach the ring; it must not hold up
        // the switch to another ring.
        await withCheckedContinuation { (done: CheckedContinuation<Void, Never>) in
            var isDone = false
            let finish = { @MainActor in
                if isDone { return }
                isDone = true
                done.resume()
            }
            Task { @MainActor in
                await client.disconnect()
                finish()
            }
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                finish()
            }
        }
        closeNow()
    }

    func closeNow() {
        isClosed = true
        hold.disarm()
        closeChannel()
        client.dispose()
        listening?.cancel()
        try? FileManager.default.removeItem(at: rawFolder)
    }

    // MARK: Connection

    private var devices: [UUID: RingDevice] = [:]
    private var current: UUID?
    private var isConnected = false
    private var lastReported = ConnectionCode.on
    private var scanNumber = 0
    private var isScanning = false
    private var isConnecting = false

    /// Cheap: asked several times a second.
    var connection: ConnectionCode {
        switch client.bluetoothAvailability() {
        case .poweredOff, .permissionDenied, .unsupported: return .off
        default: return lastReported == .off ? .on : lastReported
        }
    }

    private func report(_ code: ConnectionCode) {
        if code == lastReported { return }
        lastReported = code
        var event: Values = ["type": "connection", "state": code.rawValue]
        if code == .connected, let current {
            event["device"] = devices[current].map(values) ?? ["id": current.uuidString]
        }
        emit(event)
    }

    private func handle(_ event: RingEvent) {
        switch event {
        case .bluetoothAvailabilityChanged(let availability):
            switch availability {
            case .available:
                if lastReported == .off { report(.on) }
            case .poweredOff:
                isConnected = false
                closeChannel()
                report(.off)
            default: break
            }
        case .connectionStateChanged(let state): handle(state)
        case .discovered(let device):
            if devices.updateValue(device, forKey: device.id) == nil {
                ringLog("found a ring, connected to the phone: \(device.isSystemConnected)")
            }
        // Not twice, if they also come through the channel.
        case .recordingFileCountChanged(let count): if channel?.isReady != true { report(recordings: count) }
        case .liveHealthReading(let reading): if channel?.isReady != true { handle(reading) }
        case .liveMeasurementStateChanged(let state): if channel?.isReady != true { handle(state) }
        case .liveMeasurementFinished(let kind): if channel?.isReady != true { report(kind, "completed") }
        case .longPressVoice(let event):
            ringLog("ring SDK: button")
            hold.button(event)
        case .diagnostic(let text): ringLog("ring SDK says: \(text)")
        default: break
        }
    }

    private func handle(_ state: RingConnectionState) {
        ringLog("ring SDK: \(logged(state))")
        switch state {
        case .connected(let id):
            current = id
            isConnected = true
            report(.connected)
            listen()
        case .idle, .disconnected, .failed:
            closeChannel()
            guard isConnected else { return }
            isConnected = false
            hold.connectionLost()
            report(.disconnected)
        default: break
        }
    }

    func scan(millis: Int) async throws -> [Values] {
        // A connected ring does not advertise, and a scan would only disturb it.
        if isConnected, let current, let device = devices[current] { return [values(device)] }
        devices.removeAll()
        try await search(millis: millis) { false }
        return devices.values.filter(\.isRing).map(values)
    }

    /// Scans until `isFound`, `stopScan` or the end of the time.
    private func search(millis: Int, isFound: () -> Bool) async throws {
        stopScan()
        scanNumber += 1
        let number = scanNumber
        // Right after the start, iOS has not yet said whether Bluetooth is on.
        for _ in 0..<30 where client.bluetoothAvailability() == .unknown {
            try await pause(millis: 100)
        }
        guard number == scanNumber, !isClosed else { return }
        try client.startScanning()
        isScanning = true
        let end = Date().addingTimeInterval(Double(millis) / 1000)
        while number == scanNumber, isScanning, !isClosed, !isFound(), Date() < end {
            try await pause(millis: 100)
        }
        // Not if it was stopped already: a newer scan may be running.
        if number == scanNumber { stopScan() }
    }

    private func pause(millis: UInt64) async throws {
        try await Task.sleep(nanoseconds: millis * 1_000_000)
    }

    func stopScan() {
        guard isScanning else { return }
        isScanning = false
        client.stopScanning()
    }

    func connect(id: String) async throws {
        guard let uuid = UUID(uuidString: id) else {
            throw RingError(.unsupportedDevice, "Not a ring identifier")
        }
        stopScan()
        try await connecting {
            do {
                try await client.connect(to: uuid)
            } catch {
                report(.connectFailed)
                throw error
            }
            handle(.connected(uuid))
        }
    }

    func reconnect(id: String, macAddress: String, millis: Int) async throws -> Bool {
        func isSaved(_ device: RingDevice) -> Bool {
            device.id.uuidString.caseInsensitiveCompare(id) == .orderedSame
                || (!macAddress.isEmpty
                    && device.protocolMacAddress.caseInsensitiveCompare(macAddress) == .orderedSame)
        }
        stopScan()
        do {
            return try await connecting {
                if case .connected(let connected) = client.currentConnectionState() {
                    let isOther = devices[connected].map { !isSaved($0) }
                        ?? (connected.uuidString.caseInsensitiveCompare(id) != .orderedSame)
                    if !isOther {
                        handle(.connected(connected))
                        return true
                    }
                    closeChannel()
                    await client.disconnect()
                }
                devices.removeAll()
                try await search(millis: millis) { devices.values.contains(where: isSaved) }
                guard let device = devices.values.first(where: isSaved), !isClosed else { return false }
                try await client.connect(to: device.id)
                handle(.connected(device.id))
                return true
            }
        } catch is RingError {
            return false
        }
    }

    private func connecting<T>(_ action: () async throws -> T) async throws -> T {
        if isConnecting { throw RingError(.busy, "A connection is already being made") }
        isConnecting = true
        defer { isConnecting = false }
        return try await action()
    }

    func disconnect() async {
        closeChannel()
        await client.disconnect()
    }

    /// Returns whether the user has to forget the ring in system settings. iOS
    /// gives apps no way to do that.
    func unpair() async throws -> Bool {
        let ring = current
        let isPairedWithPhone = client.hasCurrentHIDGattService()
        ringLog("unpair: the ring SDK sees a phone pairing: \(isPairedWithPhone)")
        if isPairedWithPhone {
            do {
                _ = try await client.clearSystemBluetoothBindingInfo()
                ringLog("unpair: the ring forgot the phone")
            } catch let error as RingError {
                ringLog("unpair: the ring was not told, \(error.category.rawValue)")
                // A ring that is out of reach cannot be told, but can be let go of.
                // One that refuses because it has no pairing needs nothing.
                switch error.category {
                case .notConnected, .connectionLost, .bluetoothUnavailable, .unsupportedOperation: break
                default: throw error
                }
            }
        }
        closeChannel()
        await client.disconnect()
        current = nil
        if isPairedWithPhone { return true }
        // The ring SDK does not see every pairing.
        guard let ring else { return false }
        let isHeld = await staysConnected(ring)
        ringLog("unpair: the phone stays connected: \(isHeld)")
        return isHeld
    }

    // MARK: Commands

    // One command at a time; the SDK answers a second one with "busy".
    private var lastCommand: Task<Void, Never>?

    private func command<T>(_ action: @escaping @MainActor () async throws -> T) async throws -> T {
        let previous = lastCommand
        let task = Task { @MainActor in
            await previous?.value
            return try await action()
        }
        lastCommand = Task { @MainActor in _ = try? await task.value }
        return try await task.value
    }

    func summary() async throws -> Values {
        try await command { [self] in
            let summary = try await readSummary()
            let can = summary.capabilities
            let isCorrected = needsChannel
            listen()
            return [
                "batteryPercent": summary.battery.percent,
                "charging": summary.battery.charging,
                "firmwareVersion": summary.deviceInfo.firmwareVersion,
                "macAddress": summary.deviceInfo.macAddress,
                "features": [
                    "heartRate": can.heartRate || isCorrected,
                    "bloodOxygen": can.bloodOxygen || isCorrected,
                    "temperature": can.temperature,
                    "stress": can.pressure && !isCorrected,
                    "hrv": can.hrv || isCorrected,
                    "history": can.healthData || isCorrected,
                    "steps": can.healthData || isCorrected,
                    "holdToTalk": can.longPressRingMicrophone,
                    "ringRecordings": can.localOfflineRecording && can.offlineRecordingUpload || isCorrected,
                    "factoryReset": can.supportsMaintenance(.factoryResetAndReboot),
                ],
            ]
        }
    }

    // MARK: The channel past the ring SDK

    // Whether a ring's own feature list is wrong, for rings that were asked.
    private var hasWrongList: [UUID: Bool] = [:]
    private var channel: RingChannel?

    private var needsChannel: Bool { current.flatMap { hasWrongList[$0] } ?? false }

    private func readSummary() async throws -> RingDeviceSummary {
        let summary = try await client.readDeviceSummary()
        let can = summary.capabilities
        let info = summary.deviceInfo
        // This ring lists stress only, and gives no value for it. Heart rate,
        // blood oxygen, steps, a history of its own and recordings do work, but
        // the ring SDK
        // refuses them. Android corrects the list; here the commands go through
        // RingChannel. Only rings that were tried belong here, with the firmware
        // they were tried with: KnownRings.kt has the same one.
        // It advertises other ids than it answers with, so either pair counts.
        let isThatRing = info.firmwareVersionCode == 152
            && ((info.vendorId == 42458 && info.productId == 40961)
                || (info.vendorId == 58 && info.productId == 72))
        if let current {
            hasWrongList[current] = isThatRing && can.pressure && !can.heartRate
                && !can.bloodOxygen && !can.temperature && !can.healthData && !can.hrv
        }
        ringLog("summary: customer \(info.vendorId), product \(info.productId), "
            + "firmware \(info.firmwareVersionCode), corrected \(needsChannel)")
        return summary
    }

    /// The channel, or nil if the ring SDK can do everything for this ring.
    private func openChannel() async throws -> RingChannel? {
        guard isConnected, !isClosed, let current else {
            throw RingError(.notConnected, "Not connected")
        }
        if hasWrongList[current] == nil { _ = try await readSummary() }
        guard isConnected, !isClosed, needsChannel else { return nil }
        let channel = self.channel ?? RingChannel(id: current)
        self.channel = channel
        channel.onFrame = { [weak self] in self?.handle($0) }
        try await channel.start()
        return channel
    }

    /// For the readings that the ring takes on its schedule.
    private func listen() {
        guard needsChannel, channel?.isReady != true else { return }
        Task { @MainActor in _ = try? await openChannel() }
    }

    private func closeChannel() {
        channel?.close()
        channel = nil
        for (kind, timer) in measuring {
            timer.cancel()
            if !isClosed { report(kind, "failed") }
        }
        measuring = [:]
    }

    /// One command that uses the channel for rings that need it.
    private func command<T>(
        channel own: @escaping @MainActor (RingChannel) async throws -> T,
        otherwise: @escaping @MainActor (JyRingClient) async throws -> T
    ) async throws -> T {
        try await command { [self] in
            do {
                guard let channel = try await openChannel() else { return try await otherwise(client) }
                return try await own(channel)
            } catch let error as RingLinkError {
                throw ringError(error)
            }
        }
    }

    // Readings started through the channel, each with the end of its time.
    private var measuring: [RingLiveMeasurementKind: Task<Void, Error>] = [:]

    private func start(_ reading: RingReading, _ kind: RingLiveMeasurementKind, _ channel: RingChannel) async throws {
        _ = try await channel.ask(reading.start.command, reading.start.payload)
        measuring[kind]?.cancel()
        measuring[kind] = Task { @MainActor [weak self] in
            // The ring says when it is done, and is so within this time.
            try await Task.sleep(nanoseconds: 60_000_000_000)
            self?.measuring[kind] = nil
            self?.report(kind, "failed")
        }
        report(kind, "measuring")
    }

    private func stop(_ reading: RingReading, _ kind: RingLiveMeasurementKind, _ channel: RingChannel) async throws {
        _ = try await channel.ask(reading.stop.command, reading.stop.payload)
        end(kind, "stopped")
    }

    private func end(_ kind: RingLiveMeasurementKind, _ name: String) {
        measuring.removeValue(forKey: kind)?.cancel()
        report(kind, name)
    }

    private func handle(_ frame: RingFrame) {
        switch RingReading.event(frame) {
        case .value(let reading, let value, let seconds):
            guard let kind = RingLiveMeasurementKind(rawValue: reading.rawValue) else { return }
            unfinished.insert(kind)
            emit(["type": "reading", "kind": kind.rawValue, "value": value, "t": seconds])
        case .finished(let reading):
            guard let kind = RingLiveMeasurementKind(rawValue: reading.rawValue) else { return }
            end(kind, "completed")
        case nil: break
        }
        // The answer to a question for it has the same form.
        if frame.command == 0x3d, frame.payload.count == 2 { report(recordings: frame.payload.number(0, 2)) }
    }

    private func report(recordings count: Int) { emit(["type": "recordingCount", "count": count]) }

    func factoryReset() async throws {
        try await command { [client] in
            let result = try await client.performMaintenance(.factoryResetAndReboot)
            if !result.deviceConfirmed {
                throw RingError(.protocolViolation, "The ring did not confirm the reset")
            }
        }
    }

    func history(days: Int) async throws -> [Values] {
        let days = min(max(days, 1), 7)
        return try await command(channel: { channel in
            try await SlotHistory(link: channel).read(days: days).map { $0.mapValues { $0 } }
        }, otherwise: { client in
            var samples: [Values] = []
            for day in 0..<days {
                samples += try await client.readCombinedHealthHistory(dayOffset: day).samples.map(values)
            }
            return samples
        })
    }

    func activity() async throws -> Values {
        try await command(channel: { try await readActivity($0).mapValues { $0 } }, otherwise: { client in
            let step = try await client.readCurrentStep()
            return [
                "t": Int(step.deviceLocalSeconds),
                "steps": Int(step.steps),
                "calories": Int(step.caloriesKilocalories),
                "distance": Int(step.distanceMeters),
            ]
        })
    }

    func setMonitoring(metric: String, enabled: Bool, interval: Int) async throws -> Values {
        guard let known = RingAutoMeasurementMetric(rawValue: metric) else { throw unknown(metric) }
        return try await command(channel: { channel in
            // A schedule for what does not work only costs battery, so it can
            // only be switched off.
            if enabled, RingReading(rawValue: metric) == nil { throw RingLinkError.unsupported }
            let stored = try await setSchedule(channel, metric: metric, enabled: enabled, interval: interval)
            return ["enabled": stored.enabled, "interval": stored.interval]
        }, otherwise: { client in
            let stored = try await client.setAutoMeasurement(
                known,
                schedule: RingAutoMeasurementSchedule(
                    startHour: 0, startMinute: 0, endHour: 23, endMinute: 59,
                    enabled: enabled, intervalMinutes: UInt8(clamping: interval)))
            return ["enabled": stored.enabled, "interval": Int(stored.intervalMinutes)]
        })
    }

    private func unknown(_ name: String) -> RingError {
        RingError(.unsupportedOperation, "Unknown name \(name)")
    }

    // MARK: Live readings

    func startMeasurement(_ name: String) async throws {
        guard let kind = RingLiveMeasurementKind(rawValue: name) else { throw unknown(name) }
        try await command(channel: { [self] channel in
            guard let reading = RingReading(rawValue: name) else { throw RingLinkError.unsupported }
            try await start(reading, kind, channel)
        }, otherwise: { client in
            switch kind {
            case .heartRate: try await client.startHeartRateMeasurement()
            case .bloodOxygen: try await client.startBloodOxygenMeasurement()
            case .temperature: try await client.startTemperatureMeasurement()
            case .stress: try await client.startStressMeasurement()
            @unknown default: throw RingError(.unsupportedOperation, "Unknown measurement")
            }
        })
    }

    func stopMeasurement(_ name: String) async throws {
        guard let kind = RingLiveMeasurementKind(rawValue: name) else { throw unknown(name) }
        try await command(channel: { [self] channel in
            guard let reading = RingReading(rawValue: name) else { throw RingLinkError.unsupported }
            try await stop(reading, kind, channel)
        }, otherwise: { client in
            switch kind {
            case .heartRate: try await client.stopHeartRateMeasurement()
            case .bloodOxygen: try await client.stopBloodOxygenMeasurement()
            case .temperature: try await client.stopTemperatureMeasurement()
            case .stress: try await client.stopStressMeasurement()
            @unknown default: throw RingError(.unsupportedOperation, "Unknown measurement")
            }
        })
    }

    private func handle(_ reading: RingLiveHealthReading) {
        let kind: RingLiveMeasurementKind
        let value: Any
        let seconds: UInt64
        switch reading {
        case .heartRate(let reading):
            (kind, value, seconds) = (.heartRate, Int(reading.bpm), reading.deviceLocalSeconds)
        case .bloodOxygen(let reading):
            (kind, value, seconds) = (.bloodOxygen, Int(reading.percent), reading.deviceLocalSeconds)
        case .temperature(let reading):
            (kind, value, seconds) = (.temperature, reading.celsius, reading.deviceLocalSeconds)
        case .healthData(let reading):
            // Only the stress index. The blood pressure and glucose in the same
            // message are not measured by this ring.
            (kind, value, seconds) = (.stress, Int(reading.pressure), reading.deviceLocalSeconds)
        @unknown default: return
        }
        unfinished.insert(kind)
        emit(["type": "reading", "kind": kind.rawValue, "value": value, "t": Int(seconds)])
    }

    private var phases: [RingLiveMeasurementKind: String] = [:]

    // Kinds with a start or a reading since they last ended. The ring also
    // measures by itself, on its schedule, and may then only say that it finished.
    private var unfinished: Set<RingLiveMeasurementKind> = []

    private func handle(_ state: RingLiveMeasurementState) {
        let name: String
        switch state.phase {
        case .starting, .measuring: name = "measuring"
        case .finished: name = "completed"
        case .stopped: name = "stopped"
        case .failed: name = "failed"
        case .idle:
            phases[state.kind] = nil
            return
        default: return
        }
        report(state.kind, name)
    }

    private func report(_ kind: RingLiveMeasurementKind, _ name: String) {
        let isRepeated = phases.updateValue(name, forKey: kind) == name
        if name == "completed" {
            // Told twice: as a state and as an event.
            if unfinished.remove(kind) == nil { return }
        } else {
            if isRepeated { return }
            if name == "measuring" { unfinished.insert(kind) } else { unfinished.remove(kind) }
        }
        emit(["type": "measurement", "kind": kind.rawValue, "state": name])
    }

    // MARK: Hold to talk

    func arm(destination: String, directory: String, streamsAudio: Bool) throws {
        let folder = URL(fileURLWithPath: directory, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        hold.arm(.init(destination: destination, folder: folder, streamsAudio: streamsAudio))
    }

    func disarm() { hold.disarm() }

    // Never .translation: it makes the ring paste into whatever has the focus.
    func voiceHandled(destination: String) async throws {
        try await command { [client] in
            try await client.notifyVoiceProcessingCompleted(destination == "assistant" ? .ai : .recording)
        }
    }

    // MARK: Recordings on the ring

    func recordings() async throws -> Values {
        try await command(channel: { channel in
            let recordings = try await readRecordings(channel)
            return ["count": recordings.count, "recording": recordings.isRecording]
        }, otherwise: { client in
            let state = try await client.queryRecordingState()
            let count = try await client.queryOfflineRecordingFileCount()
            return ["count": count, "recording": state.recording]
        })
    }

    /// Ends the recording the ring is making and keeps it. False if it makes none.
    func stopRecording() async throws -> Bool {
        try await command(channel: { try await endRecording($0) }, otherwise: { client in
            let isRecording = try await client.queryRecordingState().recording
            if isRecording { try await client.stopLocalRecording() }
            return isRecording
        })
    }

    // The transfer through the channel that is going on.
    private var transferring: RecordingTransfer?

    /// The channel for a transfer. Only opening it waits for other commands: the
    /// transfer itself can take minutes.
    private func transferChannel() async throws -> RingChannel? {
        try await command { [self] in
            do { return try await openChannel() } catch let error as RingLinkError { throw ringError(error) }
        }
    }

    private func transfer(
        _ channel: RingChannel,
        audio: ([UInt8]) throws -> Void,
        mayDelete: (RecordingTransfer.Received) throws -> Bool
    ) async throws -> Bool {
        if transferring != nil { throw ringError(.busy) }
        let transfer = RecordingTransfer(link: channel)
        transferring = transfer
        defer { transferring = nil }
        var lastProgress = Date.distantPast
        do {
            return try await transfer.run(progress: { received, total in
                // Often enough for a progress bar.
                let now = Date()
                if now.timeIntervalSince(lastProgress) < 0.1 { return }
                lastProgress = now
                emit(["type": "download", "received": received, "total": total])
            }, audio: audio, mayDelete: mayDelete)
        } catch let error as RingLinkError {
            throw ringError(error)
        }
    }

    /// Saves the ring's oldest recording. The SDK deletes it from the ring as soon
    /// as the listener accepts the complete audio, so to keep it there the listener
    /// refuses after saving.
    func downloadOldest(directory: String, delete: Bool) async throws -> Values {
        let folder = URL(fileURLWithPath: directory, isDirectory: true)
        let decoder = try client.makeRecordingAudioDecoder()
        let wav = WavRecording(
            target: folder.appendingPathComponent(wavName("ring", UUID())),
            decode: { try decoder.decode(packet: $0) })
        let saved = Box<SavedAudio?>(nil)
        defer {
            wav.abort()
            decoder.dispose()
        }
        var isDeleted = false
        do {
            if let channel = try await transferChannel() {
                // As the ring recorded it: the ring SDK also reduces noise.
                try wav.start(runUp: 0)
                isDeleted = try await transfer(channel, audio: { try wav.append(Data($0)) }, mayDelete: {
                    saved.value = try wav.finish(
                        samples: $0.frames * RecordingTransfer.samples,
                        deviceSeconds: $0.firstSeconds,
                        id: $0.id)
                    return delete
                })
            } else {
                isDeleted = try await transfer { event in
                    switch event {
                    case .started(let descriptor):
                        try wav.start(runUp: descriptor.initialPlaybackTrimSamples48k / 3)
                    case .packet(let packet): try wav.append(packet.bytes)
                    case .completed(let completion):
                        saved.value = try wav.finish(
                            samples: completion.totalSamplesPerChannel,
                            deviceSeconds: Int(completion.firstDeviceTimestamp ?? 0),
                            id: completion.recordingID)
                        if !delete { throw KeepOnRing() }
                    default: break
                    }
                }
            }
        } catch {
            // Whatever happened after the file was saved, the file is good.
            if saved.value == nil { throw error }
        }
        guard let audio = saved.value else {
            throw RingError(.storageFailed, "The recording was not saved")
        }
        return [
            "path": audio.url.path,
            "millis": audio.millis,
            "t": audio.deviceSeconds,
            "id": audio.id,
            "deleted": isDeleted,
        ]
    }

    /// Deletes the ring's oldest recording if it is the one called `id`. The ring
    /// can only delete at the end of a transfer, so it is received once more.
    func deleteOldest(id: String) async throws -> Bool {
        if let channel = try await transferChannel() {
            return try await transfer(channel, audio: { _ in }, mayDelete: { $0.id == id })
        }
        let isOther = Box(false)
        do {
            return try await transfer { event in
                if case .completed(let completion) = event, completion.recordingID != id {
                    isOther.value = true
                    throw KeepOnRing()
                }
            }
        } catch {
            if isOther.value { return false }
            throw error
        }
    }

    private func transfer(_ listener: @escaping RecordingAudioProcessingListener) async throws -> Bool {
        let raw = rawFolder.appendingPathComponent("\(UUID().uuidString).raw.opus")
        defer { try? FileManager.default.removeItem(at: raw) }
        let lastProgress = Box(Date.distantPast)
        let result = try await client.downloadOldestRecording(
            processedRawDestination: raw,
            onProgress: { [weak self] progress in
                // Often enough for a progress bar.
                let now = Date()
                if now.timeIntervalSince(lastProgress.value) < 0.1 { return }
                lastProgress.value = now
                onMain {
                    self?.emit([
                        "type": "download",
                        "received": progress.receivedPacketCount,
                        "total": progress.totalPacketCount,
                    ])
                }
            },
            listener: listener)
        if case .acknowledged = result.ack { return true }
        return false
    }

    func cancelDownload() async throws {
        if let transferring { return transferring.cancel() }
        try await client.cancelOfflineRecordingUpload()
    }
}

/// The ring SDK's name for what went wrong on the channel.
private func ringError(_ error: RingLinkError) -> RingError {
    ringLog("command failed: \(error)")
    switch error {
    case .lost: return RingError(.connectionLost, "The ring did not answer")
    case .unsupported: return RingError(.unsupportedOperation, "The ring does not know this command")
    case .malformed: return RingError(.protocolViolation, "Unexpected answer from the ring")
    case .nothing: return RingError(.noRecordingFile, "The ring keeps no recording")
    case .busy: return RingError(.busy, "Another transfer is going on")
    case .cancelled: return RingError(.cancelled, "The transfer was cancelled")
    }
}

/// Thrown to the SDK so that it does not delete the recording from the ring.
private struct KeepOnRing: Error {}

/// A value that callbacks from other threads may set.
final class Box<Value>: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: Value

    init(_ value: Value) { stored = value }

    var value: Value {
        get {
            lock.lock()
            defer { lock.unlock() }
            return stored
        }
        set {
            lock.lock()
            defer { lock.unlock() }
            stored = newValue
        }
    }
}

/// Runs on the main thread, in the order of the calls.
private func onMain(_ action: @escaping @MainActor () -> Void) {
    DispatchQueue.main.async { MainActor.assumeIsolated(action) }
}

func wavName(_ prefix: String, _ session: UUID) -> String {
    let format = DateFormatter()
    format.locale = Locale(identifier: "en_US_POSIX")
    format.dateFormat = "yyyyMMdd-HHmmss"
    return "svara-\(prefix)-\(format.string(from: Date()))-\(session.uuidString.prefix(8).lowercased()).wav"
}

private extension RingDevice {
    // The type can still be unknown (0) for a ring that iOS lists as connected.
    var isRing: Bool { productType <= 1 }
}

private func logged(_ state: RingConnectionState) -> String {
    switch state {
    case .idle: return "idle"
    case .scanning: return "scanning"
    case .connecting: return "connecting"
    case .connected: return "connected"
    case .disconnecting: return "disconnecting"
    case .disconnected: return "disconnected"
    case .failed(let error): return "failed, \(error.category.rawValue): \(error.message)"
    @unknown default: return "another state"
    }
}

private func values(_ device: RingDevice) -> Values {
    [
        "id": device.id.uuidString,
        "name": device.displayName,
        "macAddress": device.protocolMacAddress,
        // The ring SDK has no real one for a ring that is connected to the phone.
        "rssi": device.rssi < -127 ? 0 : device.rssi,
        "firmwareVersion": device.firmwareVersion,
    ]
}

private func values(_ sample: RingHealthHistorySample) -> Values {
    [
        "t": Int(sample.deviceLocalSeconds),
        "steps": Int(sample.steps),
        "calories": Int(sample.caloriesKilocalories),
        "distance": Int(sample.distanceMeters),
        "sleep": sample.sleepQuality,
        "hr": sample.heartRate,
        "spo2": sample.bloodOxygen,
        "temp": sample.temperatureCelsius,
        // The raw value, as on Android. Dart turns it into milliseconds for both.
        "hrv": sample.hrv,
        "stress": sample.pressure,
    ]
}
