package com.seeknirvana.vyana_svara

import com.jy.ring.RingCapabilities
import com.jy.ring.RingDevice

/** A health feature and its place in the feature list a ring sends. */
internal enum class RingFeature(val byte: Int, val bit: Int) {
    HISTORY(0, 0x08),
    HEART_RATE(0, 0x10),
    BLOOD_OXYGEN(0, 0x20),
    HRV(0, 0x40),
    TEMPERATURE(0, 0x80),
    STRESS(1, 0x01);

    companion object {
        fun listedIn(list: ByteArray): Set<RingFeature> =
            entries.filter { list.getOrElse(it.byte) { 0 }.toInt() and it.bit != 0 }.toSet()
    }
}

/**
 * A ring whose own feature list is wrong, and what was found to work on it.
 *
 * Only rings that were tried belong here, each with the firmware it was tried
 * with: another version may do more, or send a correct list. The ids are those
 * the ring answers with once it is connected; its advertisement can have others.
 */
internal class KnownRing(
    private val customerId: Int,
    private val productId: Int,
    private val firmwareVersion: Int,
    /** What it lists, wrongly. Its ids may be shared with rings that list more. */
    private val lists: Set<RingFeature>,
    private val works: Set<RingFeature>,
    /** Whether it gives today's step total, which it can do without a history. */
    val countsSteps: Boolean,
    /** Whether its history is read with [SlotHistory]. */
    val hasSlotHistory: Boolean,
    /** Whether it makes recordings by itself and gives them out. */
    val keepsRecordings: Boolean,
) {
    /** The ring's feature list with the health features set right. The rest stays. */
    fun correct(list: ByteArray): ByteArray {
        val corrected = list.copyOf(maxOf(list.size, 2))
        for (feature in RingFeature.entries) {
            val byte = corrected[feature.byte].toInt()
            corrected[feature.byte] =
                (if (feature in works) byte or feature.bit else byte and feature.bit.inv()).toByte()
        }
        return corrected
    }

    /** The same for the list as the SDK holds it, with the recordings. */
    fun correct(list: RingCapabilities): RingCapabilities = list.copy(
        localOfflineRecording = list.localOfflineRecording || keepsRecordings,
        offlineUpload = list.offlineUpload || keepsRecordings,
        raw = correct(list.raw),
    )

    /** The corrected list with one more feature, for a single command. */
    fun correctAnd(feature: RingFeature, list: ByteArray): ByteArray = correct(list).also {
        it[feature.byte] = (it[feature.byte].toInt() or feature.bit).toByte()
    }

    companion object {
        private val rings = listOf(
            // Advertises customer 58, product 72. Heart rate, blood
            // oxygen and the step total work; stress and temperature give no
            // value. It does not know the SDK's command for history, but has
            // its own, with sleep and HRV. It lists no recordings, but four taps
            // start one, and it gives them out.
            KnownRing(
                customerId = 42458,
                productId = 40961,
                firmwareVersion = 152,
                lists = setOf(RingFeature.STRESS),
                works = setOf(RingFeature.HEART_RATE, RingFeature.BLOOD_OXYGEN),
                countsSteps = true,
                hasSlotHistory = true,
                keepsRecordings = true,
            ),
        )

        /**
         * Null for every other ring: those are taken at their word. [list] is
         * the ring's feature list, as it sent it or already corrected.
         */
        fun find(customerId: Int, productId: Int, firmwareVersion: Int, list: ByteArray): KnownRing? {
            val listed = RingFeature.listedIn(list)
            return rings.find {
                it.customerId == customerId && it.productId == productId &&
                    it.firmwareVersion == firmwareVersion && (listed == it.lists || listed == it.works)
            }
        }
    }
}

private val PAIRED_NAME = Regex("[A-Z0-9]{2,8}-([0-9A-F]{4})", RegexOption.IGNORE_CASE)

/**
 * Whether a device paired in system Bluetooth may be a ring: these are named
 * after the model and the last four digits of their own address.
 */
internal fun isPairedRingName(name: String?, address: String): Boolean {
    val digits = PAIRED_NAME.matchEntire(name.orEmpty())?.groupValues?.get(1) ?: return false
    return address.replace(":", "").endsWith(digits, ignoreCase = true)
}

/**
 * A device from system Bluetooth as the ring SDK takes it, or null if it does
 * not look like a ring. The SDK checks what it is when it connects.
 *
 * Some rings do not answer with their product type. The SDK accepts that only
 * with "device-info:ring", and then also requires that the device answers with
 * the address given here.
 */
internal fun pairedRing(name: String?, address: String, isDualMode: Boolean): RingDevice? {
    if (name == null || !isPairedRingName(name, address)) return null
    return RingDevice(
        id = address,
        displayName = name,
        rssi = 0,
        productType = 1,
        customerId = 0,
        productId = 0,
        firmwareVersion = 0,
        matchEvidence = setOf("bonded-system-ring-candidate", "device-info:ring"),
        protocolMacAddress = address,
        requiresSystemBluetoothBinding = true,
        classicBluetooth = isDualMode,
    )
}
