import Foundation
import JyBleSdk

/// Hold-to-talk. What to do with the next hold is decided beforehand, because the
/// ring waits only 350 ms for an answer.
final class HoldToTalk: @unchecked Sendable {
    struct Armed {
        let destination: String
        let folder: URL
        let streamsAudio: Bool
    }

    private static let streamBytes = 3_200 // 100 ms

    private let rawFolder: URL
    private let makeDecoder: @Sendable () throws -> JyRecordingAudioDecoder
    private let emit: @Sendable (Values) -> Void
    private let armed = Box<Armed?>(nil)

    // When the button now held was pressed; 0 when it is not held.
    private let pressedAt = Box<Int64>(0)
    // The press the latest audio session belongs to.
    private let audioPressedAt = Box<Int64>(0)

    init(
        rawFolder: URL,
        makeDecoder: @escaping @Sendable () throws -> JyRecordingAudioDecoder,
        emit: @escaping @Sendable (Values) -> Void
    ) {
        self.rawFolder = rawFolder
        self.makeDecoder = makeDecoder
        self.emit = emit
    }

    func arm(_ choice: Armed) { armed.value = choice }

    func disarm() { armed.value = nil }

    func button(_ event: LongPressVoiceEvent) {
        let destination = event.ringMicrophoneSupported ? armed.value?.destination : nil
        switch event.state {
        case .pressed:
            pressedAt.value = destination == nil ? 0 : event.receivedAtEpochMilliseconds
            send("pressed", destination: destination)
        case .released:
            send("released", destination: destination)
            endHold(RingError(.audioProcessingFailed, "The ring's microphone did not start"))
        @unknown default: break
        }
    }

    func connectionLost() { endHold(RingError(.connectionLost, "The ring disconnected")) }

    /// Every armed hold ends in "completed" or "failed", also one without audio.
    private func endHold(_ error: RingError) {
        let hasAudio = audioPressedAt.value > pressedAt.value - 1_000
        if pressedAt.value != 0, !hasAudio {
            send("failed", destination: armed.value?.destination, error: error)
        }
        pressedAt.value = 0
    }

    /// Called by the ring SDK, which waits 350 ms at most for the whole answer.
    func session(for request: RingMicSessionRequest) -> RingMicSessionConfiguration? {
        guard let armed = armed.value, let decoder = try? makeDecoder() else { return nil }
        let time = request.receivedAtEpochMilliseconds
        audioPressedAt.value = time
        let id = UUID()
        let raw = rawFolder.appendingPathComponent("\(id.uuidString).raw.opus")
        let wav = WavRecording(
            target: armed.folder.appendingPathComponent(wavName("hold", id)),
            decode: { try decoder.decode(packet: $0) })
        let pending = Box(Data())
        let session = id.uuidString

        func flush() {
            let pcm = pending.value
            if pcm.isEmpty { return }
            pending.value = Data()
            send("audio", session: session, destination: armed.destination, extra: ["pcm": pcm])
        }

        @Sendable func end() {
            decoder.dispose()
            // The SDK is still busy with its file when it calls back.
            DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 10) {
                try? FileManager.default.removeItem(at: raw)
            }
        }

        return RingMicSessionConfiguration(processedRawDestinationURL: raw) { [self] event in
            switch event {
            case .started(let descriptor):
                try wav.start(runUp: descriptor.initialPlaybackTrimSamples48k / 3)
                send("started", session: session, destination: armed.destination)
            case .packet(let packet):
                let pcm = try wav.append(packet.bytes)
                if armed.streamsAudio {
                    pending.value.append(pcm)
                    if pending.value.count >= Self.streamBytes { flush() }
                }
            case .completed(let completion):
                let saved = try wav.finish(
                    samples: completion.totalSamplesPerChannel, deviceSeconds: 0, id: "")
                flush()
                send("completed", session: session, destination: armed.destination, extra: [
                    "file": [
                        "path": saved.url.path,
                        "millis": saved.millis,
                        "t": deviceLocalSeconds(epochMillis: time),
                        "id": "",
                    ] as [String: Any],
                ])
                end()
            case .failed(let error):
                wav.abort()
                send("failed", session: session, destination: armed.destination, error: error)
                end()
            default: break
            }
        }
    }

    private func send(
        _ phase: String, session: String = "", destination: String?,
        error: RingError? = nil, extra: Values = [:]
    ) {
        var event: Values = [
            "type": "voice", "phase": phase, "session": session, "destination": destination,
        ]
        if let error {
            event["error"] = [
                "code": error.category.rawValue,
                "message": error.message,
                "retryable": error.isRetryable,
            ] as [String: Any]
        }
        emit(event.merging(extra) { $1 })
    }
}

/// A moment as the ring's clock shows it: local time, in Unix-style seconds.
func deviceLocalSeconds(epochMillis: Int64, zone: TimeZone = .current) -> Int {
    let seconds = Int(epochMillis / 1000)
    return seconds + zone.secondsFromGMT(for: Date(timeIntervalSince1970: TimeInterval(seconds)))
}
