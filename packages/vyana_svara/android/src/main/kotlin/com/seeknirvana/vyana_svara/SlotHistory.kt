package com.seeknirvana.vyana_svara

import com.jy.ring.RingErrorCode
import com.jy.ring.RingException
import java.util.TreeMap
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.launch
import kotlinx.coroutines.withTimeoutOrNull

/** One message from the ring. A long answer takes several, numbered from 1. */
internal class RingFrame(val command: Int, val packets: Int, val packet: Int, val payload: ByteArray)

/** The connection the ring SDK holds, for commands the SDK does not have. */
internal interface RingLink {
    val frames: Flow<RingFrame>

    suspend fun write(command: Int, payload: ByteArray)
}

/**
 * History of rings that keep sleep, vitals and activity apart, each with its own
 * command, instead of the one command the ring SDK knows. Reading removes
 * nothing from the ring.
 */
internal class SlotHistory(private val link: RingLink, private val timeoutMillis: Long = 5_000) {
    private enum class Kind(val command: Int, val nothing: Int, val recordSize: Int) {
        SLEEP(0x22, 0x2b, 8),
        VITALS(0x24, 0x2d, 14),
        ACTIVITY(0x21, 0x2a, 16),
    }

    /**
     * Today and the days before it, one map per five minutes, with the keys of
     * [toMap]. "sleep" is there only if the ring kept a sleep record.
     */
    suspend fun read(days: Int): List<Map<String, Any?>> {
        val slots = TreeMap<Long, MutableMap<String, Any?>>()
        for (day in 0 until days) {
            for (kind in Kind.entries) {
                val bytes = readDay(kind, day)
                val records = (bytes.indices step kind.recordSize)
                    .map { bytes.copyOfRange(it, it + kind.recordSize) }
                    .filter { it.number(0, 6) > 0 }
                    .sortedBy { it.number(0, 6) }
                for (record in records) {
                    val start = slotStart(record.number(0, 6))
                    slots.getOrPut(start) { mutableMapOf("t" to start) } += values(kind, record)
                }
            }
        }
        return slots.values.toList()
    }

    private fun values(kind: Kind, record: ByteArray): Map<String, Any?> = when (kind) {
        // Byte 7 is how much the wearer moved.
        Kind.SLEEP -> mapOf("sleep" to record.number(6, 1).toInt())
        // Bytes 8 and 9 look like a temperature but never change. Byte 12 has no
        // known meaning. Byte 13 is a quarter of the heart rate, not a reading.
        Kind.VITALS -> mapOf(
            "hr" to record.number(6, 1).toInt(),
            "spo2" to record.number(7, 1).toInt(),
            "hrv" to record.number(10, 1).toInt(),
            "stress" to record.number(11, 1).toInt(),
        )
        // Running totals for the day. Bytes 6 and 7 are the seconds covered.
        Kind.ACTIVITY -> mapOf(
            "steps" to record.number(8, 4).toInt(),
            "calories" to record.number(12, 2).toInt(),
            "distance" to record.number(14, 2).toInt(),
        )
    }

    private suspend fun readDay(kind: Kind, day: Int): ByteArray = coroutineScope {
        val answers = Channel<RingFrame>(Channel.UNLIMITED)
        val collector = launch(start = CoroutineStart.UNDISPATCHED) {
            link.frames.collect {
                if (it.command == kind.command || it.command == kind.nothing) answers.send(it)
            }
        }
        try {
            val request = byteArrayOf(day.toByte())
            link.write(kind.command, request)
            val packets = TreeMap<Int, ByteArray>()
            var expected = 0
            do {
                val frame = withTimeoutOrNull(timeoutMillis) { answers.receive() }
                    ?: throw failure(RingErrorCode.CONNECTION_LOST, "The ring did not send its whole history")
                if (frame.command == kind.nothing) return@coroutineScope ByteArray(0)
                // What a ring does with a command it does not know.
                if (frame.packets == 1 && frame.payload.contentEquals(request)) {
                    throw failure(RingErrorCode.UNSUPPORTED_OPERATION, "The ring does not answer for history")
                }
                if (expected == 0) expected = frame.packets
                val isWhole = frame.payload.isNotEmpty() && frame.payload.size % kind.recordSize == 0
                if (!isWhole || frame.packets != expected || packets.put(frame.packet, frame.payload) != null) {
                    throw failure(RingErrorCode.PROTOCOL_VIOLATION, "Unexpected history from the ring")
                }
            } while (packets.size < expected)
            packets.values.reduce(ByteArray::plus)
        } finally {
            collector.cancel()
        }
    }

    private fun failure(code: RingErrorCode, message: String) =
        RingException(code, message, code == RingErrorCode.CONNECTION_LOST, null, null)

    companion object {
        private const val SLOT_SECONDS = 300L

        /**
         * The ring stamps a record with the last second of its five minutes, such
         * as 01:04:59. Everything else here goes by the start, 01:00:00.
         */
        fun slotStart(end: Long): Long = (end - 1) / SLOT_SECONDS * SLOT_SECONDS

        /** An unsigned number, low byte first. */
        private fun ByteArray.number(from: Int, size: Int): Long =
            (size - 1 downTo 0).fold(0L) { value, i -> value shl 8 or (this[from + i].toLong() and 0xff) }
    }
}
