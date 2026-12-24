package com.seeknirvana.vyana_svara

import com.jy.ring.LiveMeasurementKind
import com.jy.ring.OpusCompletion
import com.jy.ring.OpusDescriptor
import com.jy.ring.OpusPcmDecoderSession
import java.io.File
import java.io.IOException
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.TimeZone
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder

class WavRecordingTest {
    @get:Rule
    val folder = TemporaryFolder()

    // One 20 ms packet decodes to 320 samples, all with the packet's number.
    private var isDecoderClosed = false
    private val decoder = object : OpusPcmDecoderSession {
        override fun decode(packet: ByteArray) =
            ByteArray(640) { if (it % 2 == 0) packet[0] else 0 }

        override fun close() {
            isDecoderClosed = true
        }
    }

    private fun packet(number: Int) = ByteArray(40) { number.toByte() }

    private val descriptor = OpusDescriptor("s", "opus", 16_000, 1, 20, 16_000, true, 5, false, 104, 312)

    private fun completion(samples: Long) =
        OpusCompletion(3, 3, 3, 60, "", samples, 1_000, 1_002, 0)

    @Test
    fun `saves a wav without the run-up and the filling`() {
        val target = File(folder.root, "new/voice.wav")
        val wav = WavRecording(target) { decoder }
        wav.start(descriptor)
        assertEquals((320 - 104) * 2, wav.append(packet(1)).size)
        wav.append(packet(2))
        wav.append(packet(3))
        assertFalse("not there before it is complete", target.exists())

        val saved = wav.finish(completion(samples = 640))

        val bytes = target.readBytes()
        assertEquals(44 + 640 * 2, bytes.size)
        val header = ByteBuffer.wrap(bytes).order(ByteOrder.LITTLE_ENDIAN)
        assertEquals("RIFF", String(bytes, 0, 4))
        assertEquals(bytes.size - 8, header.getInt(4))
        assertEquals("WAVEfmt ", String(bytes, 8, 8))
        assertEquals(1, header.getShort(22).toInt())
        assertEquals(16_000, header.getInt(24))
        assertEquals(16, header.getShort(34).toInt())
        assertEquals(640 * 2, header.getInt(40))
        assertEquals(1, bytes[44].toInt())
        assertEquals(3, bytes[bytes.size - 2].toInt())
        assertEquals(40, saved.millis)
        assertEquals("1000-1002-3", saved.id)
        assertTrue(isDecoderClosed)

        wav.abort()
        assertTrue("abort leaves a saved file alone", target.exists())
        assertArrayEquals(arrayOf("voice.wav"), target.parentFile!!.list())
    }

    @Test
    fun `leaves nothing behind when it is dropped`() {
        val wav = WavRecording(File(folder.root, "voice.wav")) { decoder }
        wav.start(descriptor)
        wav.append(packet(1))
        wav.abort()
        assertEquals(0, folder.root.list()!!.size)
        assertThrows(IOException::class.java) { wav.finish(completion(320)) }
    }

    @Test
    fun `a recording without audio is not saved`() {
        val wav = WavRecording(File(folder.root, "voice.wav")) { decoder }
        wav.start(descriptor)
        assertThrows(IOException::class.java) { wav.finish(completion(0)) }
        wav.abort()
        assertEquals(0, folder.root.list()!!.size)
    }

    @Test
    fun `names and times match what Dart expects`() {
        assertEquals("bloodOxygen", channelName(LiveMeasurementKind.BLOOD_OXYGEN))
        assertEquals(LiveMeasurementKind.HEART_RATE, enumByName<LiveMeasurementKind>("heartRate"))
        assertEquals(19_800, deviceLocalSeconds(0, TimeZone.getTimeZone("Asia/Kolkata")))
    }
}
