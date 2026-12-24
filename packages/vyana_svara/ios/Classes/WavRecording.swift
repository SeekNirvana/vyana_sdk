import Foundation
import JyBleSdk

/// Audio that is completely on disk.
struct SavedAudio {
    let url: URL
    let millis: Int
    let deviceSeconds: Int
    let id: String
}

/// Turns the ring's Opus packets into a WAV file: 16 kHz, mono, 16-bit.
///
/// The file has its final name only once it is complete and written through to
/// storage. Until then it ends in `.part`, and `abort` removes it.
///
/// The ring SDK calls back from one queue at a time, but not always the same one.
final class WavRecording: @unchecked Sendable {
    static let sampleRate = 16_000
    static let bytesPerSample = 2
    static let headerBytes = 44

    private let target: URL
    private let part: URL
    private let decode: (Data) throws -> Data
    private let lock = NSLock()
    private var file: FileHandle?
    private var bytesToSkip = 0
    private var bytesWritten = 0

    init(target: URL, decode: @escaping (Data) throws -> Data) {
        self.target = target
        self.part = target.appendingPathExtension("part")
        self.decode = decode
    }

    /// `runUp` is the number of samples at the start that are not part of the recording.
    func start(runUp: Int) throws {
        lock.lock()
        defer { lock.unlock() }
        try FileManager.default.createDirectory(
            at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(count: Self.headerBytes).write(to: part, options: .withoutOverwriting)
        let handle = try FileHandle(forWritingTo: part)
        try handle.seekToEnd()
        file = handle
        bytesToSkip = runUp * Self.bytesPerSample
    }

    /// Writes one packet and returns the audio in it.
    @discardableResult
    func append(_ packet: Data) throws -> Data {
        lock.lock()
        defer { lock.unlock() }
        guard let file else { throw Self.closed }
        var pcm = try decode(packet)
        if bytesToSkip > 0 {
            let skipped = min(bytesToSkip, pcm.count)
            bytesToSkip -= skipped
            pcm = Data(pcm.dropFirst(skipped))
        }
        try file.write(contentsOf: pcm)
        bytesWritten += pcm.count
        return pcm
    }

    func finish(samples: Int, deviceSeconds: Int, id: String) throws -> SavedAudio {
        lock.lock()
        defer { lock.unlock() }
        guard let file else { throw Self.closed }
        // The last packets can hold filling after the end of the recording.
        let bytes = min(bytesWritten, samples * Self.bytesPerSample)
        guard bytes > 0 else {
            throw RingError(.storageFailed, "The recording has no audio")
        }
        try file.truncate(atOffset: UInt64(Self.headerBytes + bytes))
        try file.seek(toOffset: 0)
        try file.write(contentsOf: Self.header(audioBytes: bytes))
        // Through the drive's own cache: the ring may delete its copy next.
        if fcntl(file.fileDescriptor, F_FULLFSYNC) != 0 { try file.synchronize() }
        try file.close()
        self.file = nil
        try FileManager.default.moveItem(at: part, to: target)
        syncDirectory()
        return SavedAudio(
            url: target,
            millis: bytes / Self.bytesPerSample * 1000 / Self.sampleRate,
            deviceSeconds: deviceSeconds,
            id: id)
    }

    /// Drops an unfinished recording. Does nothing after `finish`.
    func abort() {
        lock.lock()
        defer { lock.unlock() }
        try? file?.close()
        file = nil
        try? FileManager.default.removeItem(at: part)
    }

    // So that the new name survives a power loss too.
    private func syncDirectory() {
        let descriptor = open(target.deletingLastPathComponent().path, O_RDONLY)
        guard descriptor >= 0 else { return }
        fsync(descriptor)
        close(descriptor)
    }

    private static let closed = RingError(.storageFailed, "The recording is closed")

    static func header(audioBytes: Int) -> Data {
        var data = Data()
        func text(_ value: String) { data.append(contentsOf: value.utf8) }
        func number<T: FixedWidthInteger>(_ value: T) {
            withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
        }
        text("RIFF")
        number(UInt32(audioBytes + headerBytes - 8))
        text("WAVEfmt ")
        number(UInt32(16))
        number(UInt16(1)) // PCM
        number(UInt16(1)) // mono
        number(UInt32(sampleRate))
        number(UInt32(sampleRate * bytesPerSample))
        number(UInt16(bytesPerSample))
        number(UInt16(16))
        text("data")
        number(UInt32(audioBytes))
        return data
    }
}

extension RecordingAudioProcessingCompletion {
    /// Tells one recording on the ring from another. The same on Android.
    var recordingID: String {
        "\(firstDeviceTimestamp ?? 0)-\(lastDeviceTimestamp ?? 0)-\(inputFrameCount)"
    }
}
