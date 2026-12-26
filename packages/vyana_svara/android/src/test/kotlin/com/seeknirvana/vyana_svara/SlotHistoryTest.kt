package com.seeknirvana.vyana_svara

import com.jy.ring.RingErrorCode
import com.jy.ring.RingException
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test

class SlotHistoryTest {
    // 01:04:59 on some day, on the ring's clock.
    private val end = 1_798_157_099L / 86_400 * 86_400 + 3_899

    private fun bytes(vararg values: Int) = ByteArray(values.size) { values[it].toByte() }
    private fun time(at: Long) = ByteArray(6) { (at shr (8 * it)).toByte() }
    private fun sleep(at: Long, stage: Int) = time(at) + bytes(stage, 1)
    private fun vitals(at: Long) = time(at) + bytes(64, 98, 0x36, 0x01, 24, 5, 0, 16)
    private fun activity(at: Long, steps: Int) =
        time(at) + bytes(0x2c, 0x01, steps and 0xff, steps shr 8, 0, 0, 12, 0, 0x2c, 0x01)

    /** Answers with [days], and with "nothing" for what is not in it. */
    private class PretendRing(val days: Map<Pair<Int, Int>, List<ByteArray>>) : RingLink {
        override val frames = MutableSharedFlow<RingFrame>(extraBufferCapacity = 64)
        val requests = mutableListOf<Pair<Int, Int>>()

        override suspend fun write(command: Int, payload: ByteArray) {
            val request = command to payload.single().toInt()
            requests += request
            // Something else the ring says at the same time.
            frames.emit(RingFrame(0x18, 1, 1, ByteArray(7)))
            val packets = days[request]
            if (packets == null) {
                val nothing = mapOf(0x22 to 0x2b, 0x24 to 0x2d, 0x21 to 0x2a).getValue(command)
                frames.emit(RingFrame(nothing, 1, 1, ByteArray(6)))
            }
            packets?.forEachIndexed { i, packet ->
                frames.emit(RingFrame(command, packets.size, i + 1, packet))
            }
        }
    }

    private fun read(ring: RingLink, days: Int = 1) =
        runBlocking { SlotHistory(ring, timeoutMillis = 100).read(days) }

    private fun failure(vararg packets: ByteArray): RingErrorCode =
        assertThrows(RingException::class.java) {
            read(PretendRing(mapOf((0x22 to 0) to packets.toList())))
        }.code

    @Test
    fun `the three kinds of one moment become one record, at its start`() {
        val ring = PretendRing(
            mapOf(
                (0x22 to 0) to listOf(sleep(end, 3)),
                (0x24 to 0) to listOf(vitals(end)),
                (0x21 to 0) to listOf(activity(end, 4_660)),
            ),
        )
        assertEquals(
            listOf(
                mapOf<String, Any?>(
                    "t" to end - 299, "sleep" to 3, "hr" to 64, "spo2" to 98, "hrv" to 24, "stress" to 5,
                    "steps" to 4_660, "calories" to 12, "distance" to 300,
                ),
            ),
            read(ring),
        )
    }

    @Test
    fun `a record without sleep does not claim a stage`() {
        val record = read(PretendRing(mapOf((0x24 to 0) to listOf(vitals(end))))).single()
        assertEquals(setOf("t", "hr", "spo2", "hrv", "stress"), record.keys)
    }

    @Test
    fun `several packets and days are joined in order`() {
        val yesterday = end - 86_400
        val ring = PretendRing(
            mapOf(
                (0x22 to 0) to listOf(sleep(end, 3) + sleep(end + 300, 4), sleep(end + 600, 2)),
                (0x22 to 1) to listOf(sleep(yesterday, 3)),
            ),
        )
        val records = read(ring, days = 7)
        assertEquals(listOf(3, 3, 4, 2), records.map { it["sleep"] })
        assertEquals(listOf(yesterday, end, end + 300, end + 600).map { it - 299 }, records.map { it["t"] })
        assertEquals(21, ring.requests.size)
        assertEquals((0..6).toSet(), ring.requests.map { it.second }.toSet())
    }

    @Test
    fun `the first record after midnight stays in its own day`() {
        val midnight = end / 86_400 * 86_400
        assertEquals(midnight, SlotHistory.slotStart(midnight + 299))
        assertEquals(midnight, SlotHistory.slotStart(midnight + 120)) // not finished yet
        assertEquals(midnight - 300, SlotHistory.slotStart(midnight - 1))
    }

    @Test
    fun `nothing stored is an empty list`() {
        assertEquals(emptyList<Any>(), read(PretendRing(emptyMap()), days = 7))
    }

    @Test
    fun `a request sent back is no history`() {
        assertEquals(RingErrorCode.UNSUPPORTED_OPERATION, failure(bytes(0)))
    }

    @Test
    fun `half a record is an error`() {
        assertEquals(RingErrorCode.PROTOCOL_VIOLATION, failure(ByteArray(7) { 1 }))
    }

    @Test
    fun `a missing packet is an error, not a shorter day`() {
        val ring = object : RingLink {
            override val frames = MutableSharedFlow<RingFrame>(extraBufferCapacity = 64)
            override suspend fun write(command: Int, payload: ByteArray) =
                frames.emit(RingFrame(command, 2, 1, sleep(end, 3)))
        }
        val error = assertThrows(RingException::class.java) { read(ring) }
        assertEquals(RingErrorCode.CONNECTION_LOST, error.code)
    }
}
