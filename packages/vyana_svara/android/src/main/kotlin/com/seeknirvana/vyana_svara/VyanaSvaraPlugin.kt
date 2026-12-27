package com.seeknirvana.vyana_svara

import android.bluetooth.BluetoothManager
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import com.jy.ring.RingException
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock

/**
 * SVARA rings on Android. The ring SDK is created by `start` and is gone after
 * `stop`; nothing else may create it.
 */
class VyanaSvaraPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private lateinit var context: Context
    private lateinit var methods: MethodChannel
    private lateinit var events: EventChannel
    private val mainThread = Handler(Looper.getMainLooper())
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private val lifecycle = Mutex()

    private var sink: EventChannel.EventSink? = null
    private var client: SvaraClient? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        methods = MethodChannel(binding.binaryMessenger, "vyana_svara/methods")
        methods.setMethodCallHandler(this)
        events = EventChannel(binding.binaryMessenger, "vyana_svara/events")
        events.setStreamHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methods.setMethodCallHandler(null)
        events.setStreamHandler(null)
        sink = null
        client?.closeNow()
        client = null
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> answer(scope, result) { lifecycle.withLock { start() } }
            "stop" -> answer(scope, result) { lifecycle.withLock { stop() } }
            // Asked several times a second, and also when nothing is started.
            "state" -> result.success(state())
            else -> {
                val client = client
                if (client == null) {
                    result.error("NOT_STARTED", "Start SVARA first", false)
                } else {
                    answer(client.scope, result) { handle(client, call) }
                }
            }
        }
    }

    private fun start() {
        if (client != null) return
        val created = SvaraClient(context) { event -> mainThread.post { sink?.success(event) } }
        try {
            created.open()
        } catch (error: Exception) {
            created.closeNow() // so that a later start begins afresh
            throw error
        }
        client = created
    }

    private suspend fun stop() {
        val closing = client ?: return
        client = null
        closing.close()
    }

    private fun state(): Int {
        val adapter = context.getSystemService(BluetoothManager::class.java)?.adapter
        if (adapter?.isEnabled != true) return SvaraClient.OFF
        return client?.connection?.takeIf { it != SvaraClient.OFF } ?: SvaraClient.ON
    }

    private suspend fun handle(client: SvaraClient, call: MethodCall): Any? {
        fun text(name: String): String = call.argument<String>(name).orEmpty()
        fun flag(name: String): Boolean = call.argument<Boolean>(name) == true
        fun number(name: String): Long = call.argument<Number>(name)?.toLong() ?: 0
        return when (call.method) {
            "scan" -> client.scan(number("millis"))
            "stopScan" -> client.stopScan()
            "connect" -> client.connect(text("id"))
            "reconnect" -> client.reconnect(text("id"), text("macAddress"), number("millis"))
            "disconnect" -> client.disconnect()
            "unpair" -> mapOf("manualStep" to client.unpair())
            "summary" -> client.summary()
            "factoryReset" -> client.factoryReset()
            "history" -> client.history(number("days").toInt())
            "activity" -> client.activity()
            "startMeasurement" -> client.startMeasurement(text("kind"))
            "stopMeasurement" -> client.stopMeasurement(text("kind"))
            "setMonitoring" ->
                client.setMonitoring(text("metric"), flag("enabled"), number("interval").toInt())
            "armHoldToTalk" ->
                client.arm(text("destination"), text("directory"), flag("stream"))
            "disarmHoldToTalk" -> client.disarm()
            "voiceHandled" -> client.voiceHandled(text("destination"))
            "recordings" -> client.recordings()
            "stopRecording" -> client.stopRecording()
            "downloadOldest" -> client.downloadOldest(text("directory"), flag("delete"))
            "deleteOldest" -> client.deleteOldest(text("id"))
            "cancelDownload" -> client.cancelDownload()
            else -> NotImplemented
        }
    }

    private object NotImplemented

    /** Answers exactly once, whatever happens to [action]. */
    private fun answer(scope: CoroutineScope, result: MethodChannel.Result, action: suspend () -> Any?) {
        val job = scope.launch {
            val answer: () -> Unit = try {
                val value = action()
                when (value) {
                    NotImplemented -> ({ result.notImplemented() })
                    Unit -> ({ result.success(null) })
                    else -> ({ result.success(value) })
                }
            } catch (error: CancellationException) {
                ({ result.error("CANCELLED", "SVARA was stopped", true) })
            } catch (error: RingException) {
                ({ result.error(error.code.name, error.message, error.retryable) })
            } catch (error: IOException) {
                ({ result.error("STORAGE_FAILED", error.message, true) })
            } catch (error: SecurityException) {
                ({ result.error("PERMISSION_DENIED", error.message, false) })
            } catch (error: Exception) {
                Log.w("VyanaSvara", "Call failed", error)
                ({ result.error("FAILED", error.message, false) })
            }
            answer()
        }
        // The body never ran: the client was closed in the meantime.
        if (job.isCancelled) result.error("CANCELLED", "SVARA was stopped", true)
    }
}
