package com.seeknirvana.vyana_svara

import com.jy.ring.OpusCompletion
import com.jy.ring.OpusDescriptor
import com.jy.ring.OpusPcmDecoderSession
import java.io.BufferedOutputStream
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.channels.FileChannel
import java.nio.file.StandardOpenOption

/** Audio that is completely on disk. */
internal class SavedAudio(val file: File, val millis: Long, val deviceSeconds: Long, val id: String)

/**
 * Turns the ring's Opus packets into a WAV file: 16 kHz, mono, 16-bit.
 *
 * The file has its final name only once it is complete and written through to
 * storage. Until then it ends in `.part`, and [abort] removes it.
 */
internal class WavRecording(
    private val target: File,
    private val newDecoder: () -> OpusPcmDecoderSession,
) {
    private val part = File(target.path + ".part")
    private var stream: FileOutputStream? = null
    private var out: BufferedOutputStream? = null
    private var decoder: OpusPcmDecoderSession? = null
    private var bytesToSkip = 0
    private var bytesWritten = 0L

    @Synchronized
    fun start(descriptor: OpusDescriptor) {
        val directory = target.parentFile
        if (directory != null && !directory.isDirectory && !directory.mkdirs()) {
            throw IOException("Cannot create the audio folder")
        }
        decoder = newDecoder()
        // The encoder's run-up at the start is not part of the recording.
        bytesToSkip = descriptor.encoderLookaheadSamples * BYTES_PER_SAMPLE
        stream = FileOutputStream(part).also { out = BufferedOutputStream(it, 64 * 1024) }
        out!!.write(ByteArray(HEADER_BYTES))
    }

    /** Writes one packet and returns the audio in it. */
    @Synchronized
    fun append(packet: ByteArray): ByteArray {
        val out = out ?: throw IOException("The recording is closed")
        var pcm = decoder!!.decode(packet)
        if (bytesToSkip > 0) {
            val skipped = minOf(bytesToSkip, pcm.size)
            bytesToSkip -= skipped
            pcm = pcm.copyOfRange(skipped, pcm.size)
        }
        out.write(pcm)
        bytesWritten += pcm.size
        return pcm
    }

    @Synchronized
    fun finish(completion: OpusCompletion): SavedAudio {
        val stream = stream ?: throw IOException("The recording is closed")
        out!!.flush()
        // The last packets can hold filling after the end of the recording.
        val bytes = minOf(bytesWritten, completion.sampleCount * BYTES_PER_SAMPLE)
        if (bytes <= 0) throw IOException("The recording has no audio")
        val channel = stream.channel
        channel.truncate(HEADER_BYTES + bytes)
        channel.position(0)
        channel.write(ByteBuffer.wrap(header(bytes)))
        stream.fd.sync()
        close()
        if (!part.renameTo(target)) throw IOException("Cannot save ${target.name}")
        syncDirectory()
        return SavedAudio(
            file = target,
            millis = bytes / BYTES_PER_SAMPLE * 1000 / SAMPLE_RATE,
            deviceSeconds = completion.firstDeviceTimestampSeconds,
            id = recordingId(completion),
        )
    }

    /** Drops an unfinished recording. Does nothing after [finish]. */
    @Synchronized
    fun abort() {
        close()
        part.delete()
    }

    private fun close() {
        runCatching { stream?.close() }
        runCatching { decoder?.close() }
        stream = null
        out = null
        decoder = null
    }

    // So that the new name survives a power loss too. Not every storage has it.
    private fun syncDirectory() {
        val directory = target.parentFile ?: return
        runCatching {
            FileChannel.open(directory.toPath(), StandardOpenOption.READ).use { it.force(true) }
        }
    }

    companion object {
        const val SAMPLE_RATE = 16_000
        const val BYTES_PER_SAMPLE = 2
        const val HEADER_BYTES = 44

        fun header(audioBytes: Long): ByteArray =
            ByteBuffer.allocate(HEADER_BYTES).order(ByteOrder.LITTLE_ENDIAN).apply {
                put("RIFF".toByteArray())
                putInt((audioBytes + HEADER_BYTES - 8).toInt())
                put("WAVEfmt ".toByteArray())
                putInt(16)
                putShort(1) // PCM
                putShort(1) // mono
                putInt(SAMPLE_RATE)
                putInt(SAMPLE_RATE * BYTES_PER_SAMPLE)
                putShort(BYTES_PER_SAMPLE.toShort())
                putShort(16)
                put("data".toByteArray())
                putInt(audioBytes.toInt())
            }.array()
    }
}

/** Tells one recording on the ring from another. The same on iOS. */
internal fun recordingId(completion: OpusCompletion): String = listOf(
    completion.firstDeviceTimestampSeconds,
    completion.lastDeviceTimestampSeconds,
    completion.inputFrameCount,
).joinToString("-")
