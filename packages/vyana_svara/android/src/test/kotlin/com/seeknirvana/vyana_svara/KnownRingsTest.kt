package com.seeknirvana.vyana_svara

import com.jy.ring.RingCapabilities
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Test

class KnownRingsTest {
    private val stressOnly = byteArrayOf(0x00, 0x01)
    private val ring = KnownRing.find(42458, 40961, 152, stressOnly)!!

    @Test
    fun `heart rate and blood oxygen replace the stress the ring lists`() {
        assertArrayEquals(byteArrayOf(0x30, 0x00), ring.correct(byteArrayOf(0x00, 0x01)))
    }

    @Test
    fun `features that are not about health stay as the ring lists them`() {
        val listed = byteArrayOf(0x07, 0x61, 0x40, 0x10)
        assertArrayEquals(byteArrayOf(0x37, 0x60, 0x40, 0x10), ring.correct(listed))
        assertArrayEquals(byteArrayOf(0x07, 0x61, 0x40, 0x10), listed)
    }

    @Test
    fun `correcting twice changes nothing more`() {
        val once = ring.correct(byteArrayOf(0x00, 0x01))
        assertArrayEquals(once, ring.correct(once))
    }

    @Test
    fun `a schedule can be switched off for what does not work`() {
        val list = ring.correctAnd(RingFeature.TEMPERATURE, byteArrayOf(0x00, 0x01))
        assertArrayEquals(byteArrayOf(0xb0.toByte(), 0x00), list)
        assertArrayEquals(byteArrayOf(0x30, 0x00), ring.correct(list))
    }

    @Test
    fun `recordings are allowed although the ring does not list them`() {
        val corrected = ring.correct(RingCapabilities(raw = stressOnly))
        assertTrue(corrected.localOfflineRecording)
        assertTrue(corrected.offlineUpload)
        assertFalse(corrected.onlineRecording)
        assertFalse(corrected.longPressRingMicrophone)
        assertFalse(corrected.ota)
        assertArrayEquals(byteArrayOf(0x30, 0x00), corrected.raw)
    }

    @Test
    fun `every other ring is taken at its word`() {
        assertNull(KnownRing.find(42458, 40961, 153, stressOnly))
        assertNull(KnownRing.find(42458, 40962, 152, stressOnly))
        assertNull(KnownRing.find(42459, 40961, 152, stressOnly))
        assertNull(KnownRing.find(0, 0, 0, stressOnly))
    }

    @Test
    fun `a ring with the same ids that lists more is taken at its word`() {
        assertNull(KnownRing.find(42458, 40961, 152, byteArrayOf(0x38, 0x01)))
        assertNull(KnownRing.find(42458, 40961, 152, byteArrayOf(0x00, 0x00)))
        assertNull(KnownRing.find(42458, 40961, 152, byteArrayOf()))
    }

    @Test
    fun `the ring is still known once its list is corrected`() {
        assertSame(ring, KnownRing.find(42458, 40961, 152, ring.correct(stressOnly)))
    }

    @Test
    fun `a paired ring is named after its own address`() {
        assertTrue(isPairedRingName("AB123-0A1F", "11:22:33:44:0A:1F"))
        assertTrue(isPairedRingName("ab123-0a1f", "11:22:33:44:0A:1F"))
        assertFalse(isPairedRingName("AB123-0A1F", "11:22:33:44:0A:20"))
        assertFalse(isPairedRingName("My headphones", "11:22:33:44:0A:1F"))
        assertFalse(isPairedRingName("0A1F", "11:22:33:44:0A:1F"))
        assertFalse(isPairedRingName(null, "11:22:33:44:0A:1F"))
    }
}
