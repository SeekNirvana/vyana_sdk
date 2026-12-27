package com.seeknirvana.vyana_svara

import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.SystemClock
import android.util.Log
import com.jy.ring.AutoMeasurementMetric
import com.jy.ring.AutoMeasurementSchedule
import com.jy.ring.CombinedHealthHistorySample
import com.jy.ring.ConnectionState
import com.jy.ring.DeviceSummary
import com.jy.ring.HealthEvent
import com.jy.ring.HealthReading
import com.jy.ring.JyRingClient
import com.jy.ring.LiveMeasurementKind
import com.jy.ring.LiveMeasurementStatus
import com.jy.ring.OpusCompletion
import com.jy.ring.OpusDescriptor
import com.jy.ring.OpusListener
import com.jy.ring.OpusPacket
import com.jy.ring.RecordingAckResult
import com.jy.ring.RecordingDownloadOptions
import com.jy.ring.RingCapabilities
import com.jy.ring.RingDevice
import com.jy.ring.RingErrorCode
import com.jy.ring.RingException
import com.jy.ring.RingMicSessionConfig
import com.jy.ring.RingMicSessionFactory
import com.jy.ring.RingTimestamp
import com.jy.ring.SystemBindingState
import com.jy.ring.SystemUnbindingState
import com.jy.ring.VoiceButtonState
import com.jy.ring.VoiceProcessingOperation
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.IOException
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone
import java.util.UUID
import java.util.concurrent.atomic.AtomicReference
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull

/** What the app chose for the next hold of the button. */
private class Armed(val destination: String, val directory: File, val streamsAudio: Boolean)

/**
 * One life of the ring SDK. It exists only while SVARA rings are in use,
 * because the SDK listens for its ring and reconnects by itself.
 *
 * Runs on the main thread, except for the audio callbacks.
 */
internal class SvaraClient(
    private val context: Context,
    private val emit: (Map<String, Any?>) -> Unit,
) {
    val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)

    private val client = JyRingClient(context)

    // Raw audio the ring SDK insists on writing. Never handed out.
    private val rawDirectory = File(context.cacheDir, "vyana_svara")

    // One command at a time; the SDK answers a second one with BUSY.
    private val commands = Mutex()
    private val connecting = Mutex()

    private var device: RingDevice? = null
    private var isConnected = false
    private var scanStop: CompletableDeferred<Unit>? = null

    /** The last state sent to the app. */
    var connection = ON
        private set

    private val bluetoothReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            when (intent.getIntExtra(BluetoothAdapter.EXTRA_STATE, BluetoothAdapter.ERROR)) {
                BluetoothAdapter.STATE_OFF -> {
                    isConnected = false
                    report(OFF)
                }
                BluetoothAdapter.STATE_ON -> report(ON)
            }
        }
    }

    /** Call once. The SDK can report as soon as it is listened to. */
    fun open() {
        // The app decides when to reconnect.
        client.setSystemConnectionAutoConnect(false)
        client.setRingMicSessionFactory(RingMicSessionFactory { newHold(it.receivedAtEpochMillis) })
        rawDirectory.deleteRecursively()
        rawDirectory.mkdirs()
        context.registerReceiver(bluetoothReceiver, IntentFilter(BluetoothAdapter.ACTION_STATE_CHANGED))
        scope.launch { client.connectionState.collect(::onConnectionState) }
        scope.launch { watchBonding() }
        scope.launch { watchHealth() }
        scope.launch { watchMeasurements() }
        scope.launch { watchVoiceButton() }
        scope.launch {
            client.recordingFileCount.collect { count ->
                if (count != null) emit(mapOf("type" to "recordingCount", "count" to count))
            }
        }
        scope.launch { client.systemBindingRequests.collect { if (it.androidRequest) bond(it.address) } }
        scope.launch {
            client.recordingDownloadProgress.collect { progress ->
                if (progress == null || progress.packetIndex <= 0) return@collect
                emit(
                    mapOf(
                        "type" to "download",
                        "received" to progress.packetIndex,
                        "total" to progress.totalPackets.takeIf { it > 0 },
                    ),
                )
                delay(100) // often enough for a progress bar
            }
        }
    }

    suspend fun close() {
        runCatching { withTimeoutOrNull(3_000) { client.disconnect() } }
        closeNow()
    }

    fun closeNow() {
        armed = null
        runCatching { context.unregisterReceiver(bluetoothReceiver) }
        runCatching { client.dispose() }
        scope.cancel()
        rawDirectory.deleteRecursively()
    }

    // Connection

    private fun report(state: Int) {
        if (state == connection) return
        connection = state
        emit(
            mapOf(
                "type" to "connection",
                "state" to state,
                "device" to device?.takeIf { state == CONNECTED }?.toMap(),
            ),
        )
    }

    private fun onConnectionState(state: ConnectionState) {
        when (state) {
            ConnectionState.CONNECTED -> {
                isConnected = true
                bondReconnect?.cancel()
                bondReconnect = null
                report(CONNECTED)
            }
            ConnectionState.IDLE, ConnectionState.DISCONNECTED, ConnectionState.ERROR -> {
                if (!isConnected) return
                isConnected = false
                endHold(RingErrorCode.CONNECTION_LOST.name, "The ring disconnected")
                if (SystemClock.elapsedRealtime() < bondReconnectUntil) {
                    // Pairing has the ring reconnect once. Give it time before
                    // calling that a disconnect.
                    bondReconnectUntil = 0
                    bondReconnect = scope.launch {
                        delay(BOND_RECONNECT_MILLIS)
                        bondReconnect = null
                        if (!isConnected) report(DISCONNECTED)
                    }
                } else {
                    report(DISCONNECTED)
                }
            }
            else -> Unit
        }
    }

    suspend fun scan(millis: Long): List<Map<String, Any?>> {
        // A connected ring does not advertise, and a scan would only disturb it.
        device?.takeIf { isConnected }?.let { return listOf(it.toMap()) }
        stopScan()
        val stop = CompletableDeferred<Unit>()
        scanStop = stop
        client.startScan()
        addPairedRings()
        try {
            withTimeoutOrNull(millis) { stop.await() }
        } finally {
            // Not if it was stopped already: a newer scan may be running.
            if (scanStop === stop) stopScan()
        }
        return foundRings().map { it.toMap() }
    }

    // Rings the last scan got from system Bluetooth rather than from the SDK.
    private var pairedRings = emptyList<RingDevice>()

    private fun foundRings(): List<RingDevice> =
        (client.scannedDevices.value + pairedRings).filter { it.isRing }.distinctBy { it.id }

    /**
     * A ring paired in system Bluetooth stays connected to the phone and does
     * not advertise, so a scan misses it. The SDK adds those it connected to
     * before, and paired ones with two kinds of names. This adds the others.
     */
    private fun addPairedRings() {
        pairedRings = try {
            val adapter = context.getSystemService(BluetoothManager::class.java)?.adapter
            adapter?.bondedDevices.orEmpty().mapNotNull { device ->
                if (device.type == BluetoothDevice.DEVICE_TYPE_CLASSIC) return@mapNotNull null
                val isDualMode = device.type == BluetoothDevice.DEVICE_TYPE_DUAL
                pairedRing(device.name, device.address, isDualMode)
                    ?.also { RingSdkInternals.addPaired(client, it, device) }
            }
        } catch (error: ReflectiveOperationException) {
            emptyList()
        } catch (error: SecurityException) {
            emptyList() // no permission to see paired devices
        }
    }

    fun stopScan() {
        val stop = scanStop ?: return
        scanStop = null
        client.stopScan()
        stop.complete(Unit)
    }

    suspend fun connect(id: String) = connecting.withLock {
        stopScan()
        device = foundRings().find { it.id == id }
        known = null
        try {
            client.connect(id)
        } catch (error: RingException) {
            report(CONNECT_FAILED)
            throw error
        }
        onConnectionState(ConnectionState.CONNECTED)
    }

    suspend fun reconnect(id: String, macAddress: String, millis: Long): Boolean =
        connecting.withLock {
            stopScan()
            fun RingDevice.isSaved() = this.id.equals(id, ignoreCase = true) ||
                (macAddress.isNotEmpty() && protocolMacAddress.equals(macAddress, ignoreCase = true))

            try {
                // The SDK reconnects by itself after a short loss of contact.
                if (client.connectionState.value == ConnectionState.CONNECTING) {
                    withTimeoutOrNull(millis) {
                        client.connectionState.first { it != ConnectionState.CONNECTING }
                    }
                }
                if (client.connectionState.value == ConnectionState.CONNECTED) {
                    if (device?.isSaved() != false) {
                        onConnectionState(ConnectionState.CONNECTED)
                        return true
                    }
                    client.disconnect()
                }
                // A ring paired in system Bluetooth is listed at once, even when
                // it does not advertise.
                client.startScan()
                val found = try {
                    withTimeoutOrNull(millis) {
                        client.scannedDevices.first { list -> list.any { it.isSaved() } }
                    }?.first { it.isSaved() }
                } finally {
                    client.stopScan()
                }
                if (found == null) return false
                device = found
                known = null
                client.connect(found.id)
                onConnectionState(ConnectionState.CONNECTED)
                true
            } catch (error: RingException) {
                false
            }
        }

    suspend fun disconnect() = client.disconnect()

    /** Returns whether the user has to forget the ring in system settings. */
    suspend fun unpair(): Boolean {
        try {
            client.clearDeviceBinding()
        } catch (error: RingException) {
            // A ring that is out of reach cannot be told, but can be let go of.
            if (error.code !in OUT_OF_REACH) throw error
        }
        try {
            client.disconnect()
        } catch (error: RingException) {
            if (error.code !in OUT_OF_REACH) throw error
        }
        val removed = try {
            client.removeSystemBinding().state
        } catch (error: RingException) {
            SystemUnbindingState.MANUAL_ACTION_REQUIRED
        }
        device = null
        return removed == SystemUnbindingState.MANUAL_ACTION_REQUIRED
    }

    // Pairing in system Bluetooth

    private var hasRequestedBond = false
    private var bondReconnectUntil = 0L
    private var bondReconnect: Job? = null

    private suspend fun bond(address: String) {
        repeat(5) { attempt ->
            try {
                client.requestSystemBinding(address)
                return // watchBonding reports how it goes
            } catch (error: RingException) {
                if (error.code != RingErrorCode.BUSY || attempt == 4) {
                    reportPairing("refused")
                    return
                }
                delay((attempt + 1) * 500L)
            }
        }
    }

    private suspend fun watchBonding(): Unit = client.systemBindingState.collect { result ->
        when (result?.state) {
            SystemBindingState.REQUESTED -> {
                hasRequestedBond = true
                reportPairing("requested")
            }
            SystemBindingState.ALREADY_BONDED -> if (hasRequestedBond) {
                hasRequestedBond = false
                bondReconnectUntil = SystemClock.elapsedRealtime() + BOND_RECONNECT_MILLIS
                reportPairing("paired")
            }
            SystemBindingState.NOT_REQUIRED -> reportPairing("notNeeded")
            SystemBindingState.REQUEST_REJECTED,
            SystemBindingState.CANCELLED_OR_REJECTED,
            SystemBindingState.TIMED_OUT -> {
                hasRequestedBond = false
                reportPairing("refused")
            }
            null -> Unit
        }
    }

    private fun reportPairing(state: String) = emit(mapOf("type" to "pairing", "state" to state))

    // Commands

    private suspend fun <T> command(action: suspend () -> T): T = commands.withLock {
        if (bondReconnect != null) {
            withTimeoutOrNull(BOND_RECONNECT_MILLIS) {
                client.connectionState.first { it == ConnectionState.CONNECTED }
            }
        }
        action()
    }

    // Set when the connected ring's feature list has to be corrected.
    private var known: KnownRing? = null

    private suspend fun readSummary(): DeviceSummary {
        val summary = client.readDeviceSummary()
        known = KnownRing.find(
            summary.device.customerId,
            summary.device.productId,
            summary.firmwareVersion,
            summary.capabilities.raw,
        )
        Log.d(
            "VyanaSvara",
            "Ring ${summary.device.customerId}/${summary.device.productId}, " +
                "firmware ${summary.firmwareVersion}, features " +
                summary.capabilities.raw.joinToString("") { "%02x".format(it) } +
                if (known == null) "" else ", corrected",
        )
        return summary
    }

    /**
     * Corrects the feature list of a known ring, and returns what the SDK then
     * holds for true: it refuses what is not in its list.
     */
    private fun correctFeatures(): RingCapabilities? = try {
        val listed = RingSdkInternals.capabilities(client)
        val corrected = known?.let { known -> listed?.let(known::correct) }
        if (corrected != null) RingSdkInternals.setCapabilities(client, corrected)
        corrected ?: listed
    } catch (error: ReflectiveOperationException) {
        null
    }

    /**
     * Runs one command with one more feature allowed. Not for longer: a feature
     * can stand for several commands, of which others do not work.
     */
    private suspend fun <T> allowing(feature: RingFeature, action: suspend () -> T): T {
        try {
            val known = known
            val listed = RingSdkInternals.capabilities(client)
            if (known != null && listed != null) {
                RingSdkInternals.setCapabilities(client, listed.copy(raw = known.correctAnd(feature, listed.raw)))
            }
        } catch (error: ReflectiveOperationException) {
            // The SDK then refuses the command, as it does for other rings.
        }
        try {
            return action()
        } finally {
            correctFeatures()
        }
    }

    /** A command that the SDK refuses if the ring's feature list does not allow it. */
    private suspend fun <T> listedCommand(action: suspend () -> T): T = command {
        // The SDK forgets the corrected list when the connection is lost.
        if (known != null && correctFeatures() == null) {
            readSummary()
            correctFeatures()
        }
        action()
    }

    suspend fun summary(): Map<String, Any?> = command {
        val summary = readSummary()
        val can = correctFeatures() ?: summary.capabilities
        mapOf(
            "batteryPercent" to summary.batteryPercent,
            // The SDK gives the version as one number on Android.
            "firmwareVersion" to summary.firmwareVersion.toString(),
            "macAddress" to summary.device.protocolMacAddress,
            "features" to mapOf(
                "heartRate" to can.heartRate,
                "bloodOxygen" to can.bloodOxygen,
                "temperature" to can.temperature,
                "stress" to can.pressure,
                "hrv" to (can.hrv || known?.hasSlotHistory == true),
                "history" to (can.healthData || known?.hasSlotHistory == true),
                "steps" to (can.healthData || known?.countsSteps == true),
                "holdToTalk" to can.longPressRingMicrophone,
                "ringRecordings" to (can.localOfflineRecording && can.offlineUpload),
                "factoryReset" to true,
            ),
        )
    }

    suspend fun factoryReset(): Unit = command { client.factoryResetAndReboot() }

    suspend fun history(days: Int): List<Map<String, Any?>> = listedCommand {
        if (known == null) readSummary()
        if (known?.hasSlotHistory == true) {
            val link = try {
                RingSdkInternals.link(client)
            } catch (error: ReflectiveOperationException) {
                throw RingException(
                    RingErrorCode.UNSUPPORTED_OPERATION, "No way to ask for history", false, error, null,
                )
            } ?: throw RingException(RingErrorCode.NOT_CONNECTED, "Not connected", true, null, null)
            return@listedCommand SlotHistory(link).read(days.coerceIn(1, 7))
        }
        val watched = try {
            RingSdkInternals.watchHistory(client)
        } catch (error: ReflectiveOperationException) {
            null // a ring that does not know the command may then disconnect
        }
        val records = (0 until days.coerceIn(1, 7)).flatMap { day ->
            client.health.readCombinedHistory(day).map { it.toMap() }
        }
        if (watched != null && !watched.hasAnswered()) {
            throw RingException(
                RingErrorCode.UNSUPPORTED_OPERATION, "The ring does not answer for history", false, null, null,
            )
        }
        records
    }

    suspend fun activity(): Map<String, Any?> = listedCommand {
        val read = suspend { client.health.readCurrentActivity() }
        // The SDK wants the feature for history here.
        val activity = if (known?.countsSteps == true) allowing(RingFeature.HISTORY, read) else read()
        mapOf(
            "t" to activity.timestamp.deviceLocalSeconds,
            "steps" to activity.steps,
            "calories" to activity.caloriesKcal,
            "distance" to activity.distanceMeters,
        )
    }

    suspend fun setMonitoring(metric: String, enabled: Boolean, interval: Int): Map<String, Any?> =
        listedCommand {
            val kind = enumByName<AutoMeasurementMetric>(metric)
            val schedule = AutoMeasurementSchedule(
                startHour = 0,
                startMinute = 0,
                endHour = 23,
                endMinute = 59,
                enabled = enabled,
                intervalMinutes = interval,
            )
            val set = suspend { client.health.setAutoMeasurement(kind, schedule) }
            // A schedule for what does not work only costs battery, so it can
            // always be switched off.
            val stored = if (enabled) set() else allowing(RingFeature.valueOf(kind.name), set)
            mapOf("enabled" to stored.enabled, "interval" to stored.intervalMinutes)
        }

    // Live readings

    suspend fun startMeasurement(kind: String) =
        listedCommand { client.health.startMeasurement(enumByName<LiveMeasurementKind>(kind)) }

    suspend fun stopMeasurement(kind: String) =
        listedCommand { client.health.stopMeasurement(enumByName<LiveMeasurementKind>(kind)) }

    // Kinds with a start or a reading since they last ended. The ring also
    // measures by itself, on its schedule, and the SDK's states do not show that.
    private val unfinished = mutableSetOf<LiveMeasurementKind>()

    private suspend fun watchHealth(): Unit = client.health.events.collect { event ->
        if (event is HealthEvent.MeasurementFinished) {
            if (unfinished.remove(event.kind)) reportMeasurement(event.kind, "completed")
            return@collect
        }
        val reading = (event as? HealthEvent.Reading)?.value ?: return@collect
        val (kind, value) = when (reading) {
            is HealthReading.HeartRate -> LiveMeasurementKind.HEART_RATE to reading.bpm
            is HealthReading.BloodOxygen -> LiveMeasurementKind.BLOOD_OXYGEN to reading.percent
            is HealthReading.Temperature -> LiveMeasurementKind.TEMPERATURE to reading.celsius
            // Only the stress index. The blood pressure and glucose in the same
            // message are not measured by this ring.
            is HealthReading.Combined -> LiveMeasurementKind.STRESS to reading.pressure
        }
        unfinished += kind
        emit(
            mapOf(
                "type" to "reading",
                "kind" to channelName(kind),
                "value" to value,
                "t" to reading.timestamp.deviceLocalSeconds,
            ),
        )
    }

    private suspend fun watchMeasurements() {
        val last = mutableMapOf<LiveMeasurementKind, LiveMeasurementStatus>()
        client.health.measurementStates.collect { states ->
            for ((kind, state) in states) {
                if (last.put(kind, state.status) == state.status) continue
                val name = when (state.status) {
                    // The ring's own message says that it is completed.
                    LiveMeasurementStatus.IDLE, LiveMeasurementStatus.COMPLETED -> continue
                    LiveMeasurementStatus.MEASURING -> "measuring"
                    LiveMeasurementStatus.STOPPED -> "stopped"
                    LiveMeasurementStatus.TIMED_OUT,
                    LiveMeasurementStatus.DISCONNECTED -> "failed"
                }
                if (name == "measuring") unfinished += kind else unfinished -= kind
                reportMeasurement(kind, name)
            }
        }
    }

    private fun reportMeasurement(kind: LiveMeasurementKind, state: String) =
        emit(mapOf("type" to "measurement", "kind" to channelName(kind), "state" to state))

    // Hold to talk

    @Volatile
    private var armed: Armed? = null

    // When the button now held was pressed; 0 when it is not held.
    private var pressedAt = 0L

    // The press the latest audio session belongs to.
    @Volatile
    private var audioPressedAt = 0L

    suspend fun arm(destination: String, directory: String, streamsAudio: Boolean) {
        val folder = File(directory)
        withContext(Dispatchers.IO) { requireFolder(folder) }
        armed = Armed(destination, folder, streamsAudio)
    }

    fun disarm() {
        armed = null
    }

    private suspend fun watchVoiceButton(): Unit = client.longPressVoiceEvents.collect { event ->
        val destination = armed?.destination?.takeIf { event.ringMicrophoneSupported }
        when (event.state) {
            VoiceButtonState.PRESSED -> {
                pressedAt = if (destination == null) 0 else event.receivedAtEpochMillis
                emitVoice("pressed", destination = destination)
            }
            VoiceButtonState.RELEASED -> {
                emitVoice("released", destination = destination)
                endHold("NO_AUDIO", "The ring's microphone did not start")
            }
        }
    }

    /** Every armed hold ends in "completed" or "failed", also one without audio. */
    private fun endHold(code: String, message: String) {
        val hasAudio = audioPressedAt > pressedAt - 1_000
        if (pressedAt != 0L && !hasAudio) emitFailure("", armed?.destination, code, message, true)
        pressedAt = 0
    }

    /** Called by the SDK, which waits 350 ms at most for the whole answer. */
    private fun newHold(pressedAt: Long): RingMicSessionConfig? {
        val armed = armed ?: return null
        audioPressedAt = pressedAt
        val session = UUID.randomUUID().toString()
        val wav = WavRecording(File(armed.directory, fileName("hold", session)), client::createOpusPcmDecoderSession)
        return RingMicSessionConfig(
            rawFile(session),
            HoldListener(armed, session, pressedAt, wav),
        )
    }

    private inner class HoldListener(
        private val armed: Armed,
        private val session: String,
        private val pressedAt: Long,
        private val wav: WavRecording,
    ) : OpusListener {
        private val pending = ByteArrayOutputStream()

        override fun onStreamStarted(descriptor: OpusDescriptor) {
            wav.start(descriptor)
            emitVoice("started", session, armed.destination)
        }

        override fun onPacket(packet: OpusPacket) {
            val pcm = wav.append(packet.bytes)
            if (!armed.streamsAudio) return
            pending.write(pcm)
            if (pending.size() >= STREAM_BYTES) flush()
        }

        private fun flush() {
            if (pending.size() == 0) return
            emitVoice("audio", session, armed.destination, "pcm" to pending.toByteArray())
            pending.reset()
        }

        override fun onCompleted(completion: OpusCompletion) {
            val saved = wav.finish(completion)
            flush()
            emitVoice(
                "completed", session, armed.destination,
                "file" to mapOf(
                    "path" to saved.file.path,
                    "millis" to saved.millis,
                    "t" to deviceLocalSeconds(pressedAt),
                    "id" to "",
                ),
            )
            removeRawFile()
        }

        override fun onError(error: RingException) = fail(error.code.name, error.message.orEmpty(), error.retryable)

        override fun onCancelled() = fail(RingErrorCode.CANCELLED.name, "The recording was cancelled", true)

        private fun fail(code: String, message: String, retryable: Boolean) {
            wav.abort()
            emitFailure(session, armed.destination, code, message, retryable)
            removeRawFile()
        }

        // The SDK is still busy with its file when it calls back.
        private fun removeRawFile() {
            scope.launch {
                delay(10_000)
                rawFile(session).delete()
            }
        }
    }

    private fun emitVoice(
        phase: String,
        session: String = "",
        destination: String? = null,
        vararg extra: Pair<String, Any?>,
    ) = emit(mapOf("type" to "voice", "phase" to phase, "session" to session, "destination" to destination) + extra)

    private fun emitFailure(
        session: String,
        destination: String?,
        code: String,
        message: String,
        retryable: Boolean,
    ): Unit = emitVoice(
        "failed", session, destination,
        "error" to mapOf("code" to code, "message" to message, "retryable" to retryable),
    )

    // Never TRANSLATION: it makes the ring paste into whatever has the focus.
    suspend fun voiceHandled(destination: String): Unit = command {
        client.notifyVoiceProcessingCompleted(
            if (destination == "assistant") VoiceProcessingOperation.AI else VoiceProcessingOperation.RECORDING,
        )
    }

    // Recordings on the ring

    suspend fun recordings(): Map<String, Any?> = listedCommand {
        val state = client.readRecordingState()
        mapOf("count" to client.readRecordingFileCount(), "recording" to state.recording)
    }

    /** Ends the recording the ring is making and keeps it. False if it makes none. */
    suspend fun stopRecording(): Boolean = listedCommand {
        val isRecording = client.readRecordingState().recording
        if (isRecording) client.stopRingRecording()
        isRecording
    }

    /**
     * Saves the ring's oldest recording. The SDK deletes it from the ring as soon
     * as the listener accepts the complete audio, so to keep it there the listener
     * refuses after saving.
     */
    suspend fun downloadOldest(directory: String, delete: Boolean): Map<String, Any?> {
        val folder = File(directory)
        withContext(Dispatchers.IO) { requireFolder(folder) }
        val session = UUID.randomUUID().toString()
        val wav = WavRecording(File(folder, fileName("ring", session)), client::createOpusPcmDecoderSession)
        val saved = AtomicReference<SavedAudio?>()
        val listener = object : TransferListener() {
            override fun onStreamStarted(descriptor: OpusDescriptor) = wav.start(descriptor)
            override fun onPacket(packet: OpusPacket) {
                wav.append(packet.bytes)
            }

            override fun onCompleted(completion: OpusCompletion) {
                saved.set(wav.finish(completion))
                if (!delete) throw KeepOnRing()
            }
        }
        val isDeleted = try {
            transfer(session, listener)
        } catch (error: Exception) {
            // Whatever happened after the file was saved, the file is good.
            if (saved.get() == null) throw error
            false
        } finally {
            wav.abort()
        }
        val audio = saved.get() ?: throw IOException("The recording was not saved")
        return mapOf(
            "path" to audio.file.path,
            "millis" to audio.millis,
            "t" to audio.deviceSeconds,
            "id" to audio.id,
            "deleted" to isDeleted,
        )
    }

    /**
     * Deletes the ring's oldest recording if it is the one called [id]. The ring
     * can only delete at the end of a transfer, so it is received once more.
     */
    suspend fun deleteOldest(id: String): Boolean {
        val isOther = AtomicReference(false)
        val listener = object : TransferListener() {
            override fun onCompleted(completion: OpusCompletion) {
                if (recordingId(completion) != id) {
                    isOther.set(true)
                    throw KeepOnRing()
                }
            }
        }
        return try {
            transfer(UUID.randomUUID().toString(), listener)
        } catch (error: Exception) {
            if (!isOther.get()) throw error
            false
        }
    }

    private suspend fun transfer(session: String, listener: OpusListener): Boolean {
        val raw = rawFile(session)
        // Only the start is refused, and a transfer can take minutes.
        listedCommand { }
        try {
            return client.downloadOldestRecording(raw, RecordingDownloadOptions(), listener).ack is
                RecordingAckResult.Acknowledged
        } finally {
            raw.delete()
        }
    }

    suspend fun cancelDownload() = client.cancelRecordingTransfer()

    private fun rawFile(session: String) = File(rawDirectory, "$session.raw.opus")

    private fun requireFolder(folder: File) {
        if (!folder.isDirectory && !folder.mkdirs()) {
            throw IOException("Cannot create the audio folder")
        }
    }

    companion object {
        // The numbers of BluetoothState in vyana_sdk.
        const val OFF = 0
        const val ON = 1
        const val CONNECTED = 2
        const val CONNECT_FAILED = 3
        const val DISCONNECTED = 4

        private const val BOND_RECONNECT_MILLIS = 20_000L
        private const val STREAM_BYTES = 3_200 // 100 ms

        private val OUT_OF_REACH = setOf(
            RingErrorCode.NOT_CONNECTED,
            RingErrorCode.CONNECTION_LOST,
            RingErrorCode.BLUETOOTH_UNAVAILABLE,
        )
    }
}

/** Thrown to the SDK so that it does not delete the recording from the ring. */
private class KeepOnRing : Exception("The app keeps this recording on the ring")

private abstract class TransferListener : OpusListener {
    override fun onStreamStarted(descriptor: OpusDescriptor) = Unit
    override fun onPacket(packet: OpusPacket) = Unit
    override fun onError(error: RingException) = Unit
    override fun onCancelled() = Unit
}

// The SDK's list can hold its bonded ring before the type is known (0).
private val RingDevice.isRing get() = productType <= 1

private fun RingDevice.toMap(): Map<String, Any?> = mapOf(
    "id" to id,
    "name" to displayName,
    "macAddress" to protocolMacAddress,
    "rssi" to rssi,
    "firmwareVersion" to firmwareVersion.toString(),
)

internal fun CombinedHealthHistorySample.toMap(): Map<String, Any?> = mapOf(
    "t" to timestamp.deviceLocalSeconds,
    "steps" to steps,
    "calories" to caloriesKcal,
    "distance" to distanceMeters,
    "sleep" to sleepQuality,
    "hr" to heartRate,
    "spo2" to bloodOxygen,
    "temp" to temperatureCelsius,
    // The raw value, as on iOS. Dart turns it into milliseconds for both.
    "hrv" to hrv,
    "stress" to pressure,
)

/** `heartRate` for `HEART_RATE`. */
internal fun channelName(value: Enum<*>): String = value.name.lowercase(Locale.ROOT)
    .split('_')
    .reduce { name, word -> name + word.replaceFirstChar { it.titlecase(Locale.ROOT) } }

internal inline fun <reified T : Enum<T>> enumByName(name: String): T =
    enumValues<T>().firstOrNull { channelName(it) == name }
        ?: throw RingException(RingErrorCode.UNSUPPORTED_OPERATION, "Unknown name $name", false, null, null)

/** A moment as the ring's clock shows it: local time, in Unix-style seconds. */
internal fun deviceLocalSeconds(epochMillis: Long, zone: TimeZone = TimeZone.getDefault()): Long =
    (epochMillis + zone.getOffset(epochMillis)) / 1000

private fun fileName(prefix: String, session: String): String {
    val time = SimpleDateFormat("yyyyMMdd-HHmmss", Locale.US).format(Date())
    return "svara-$prefix-$time-${session.take(8)}.wav"
}
