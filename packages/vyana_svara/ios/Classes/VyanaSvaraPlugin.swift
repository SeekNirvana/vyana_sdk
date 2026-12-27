import Flutter
import JyBleSdk
import UIKit

/// SVARA rings on iOS. The ring SDK is created by `start` and is gone after
/// `stop`; nothing else may create it.
@MainActor
public final class VyanaSvaraPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
    private var sink: FlutterEventSink?
    private var client: SvaraClient?
    private var closing: Task<Void, Never>?

    public nonisolated static func register(with registrar: FlutterPluginRegistrar) {
        MainActor.assumeIsolated {
            let plugin = VyanaSvaraPlugin()
            let methods = FlutterMethodChannel(
                name: "vyana_svara/methods", binaryMessenger: registrar.messenger())
            registrar.addMethodCallDelegate(plugin, channel: methods)
            let events = FlutterEventChannel(
                name: "vyana_svara/events", binaryMessenger: registrar.messenger())
            events.setStreamHandler(plugin)
        }
    }

    public nonisolated func detachFromEngine(for registrar: FlutterPluginRegistrar) {
        MainActor.assumeIsolated {
            sink = nil
            client?.closeNow()
            client = nil
        }
    }

    public nonisolated func onListen(
        withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink
    ) -> FlutterError? {
        MainActor.assumeIsolated { sink = events }
        return nil
    }

    public nonisolated func onCancel(withArguments arguments: Any?) -> FlutterError? {
        MainActor.assumeIsolated { sink = nil }
        return nil
    }

    public nonisolated func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        MainActor.assumeIsolated {
            // Asked several times a second, and also when nothing is started.
            if call.method == "state" {
                result((client?.connection ?? .on).rawValue)
                return
            }
            Task { @MainActor in
                do {
                    let value = try await answer(call)
                    result(value.map(encoded) ?? nil)
                } catch let error as RingError {
                    result(FlutterError(
                        code: error.category.rawValue, message: error.message, details: error.isRetryable))
                } catch is NotImplemented {
                    result(FlutterMethodNotImplemented)
                } catch is NotStarted {
                    result(FlutterError(code: "notStarted", message: "Start SVARA first", details: false))
                } catch is CancellationError {
                    result(FlutterError(code: "cancelled", message: "SVARA was stopped", details: true))
                } catch {
                    result(FlutterError(
                        code: "storageFailed", message: error.localizedDescription, details: true))
                }
            }
        }
    }

    private struct NotImplemented: Error {}
    private struct NotStarted: Error {}

    private func start() async {
        await closing?.value
        if client != nil { return }
        client = SvaraClient { [weak self] event in self?.sink?(encoded(event)) }
    }

    private func stop() async {
        if let client {
            self.client = nil
            closing = Task { await client.close() }
        }
        await closing?.value
    }

    private func answer(_ call: FlutterMethodCall) async throws -> Any? {
        let arguments = call.arguments as? [String: Any] ?? [:]
        func text(_ name: String) -> String { arguments[name] as? String ?? "" }
        func flag(_ name: String) -> Bool { arguments[name] as? Bool ?? false }
        func number(_ name: String) -> Int { arguments[name] as? Int ?? 0 }

        switch call.method {
        case "start":
            await start()
            return nil
        case "stop":
            await stop()
            return nil
        default: break
        }
        guard let client else { throw NotStarted() }
        switch call.method {
        case "scan": return try await client.scan(millis: number("millis"))
        case "stopScan": client.stopScan()
        case "connect": try await client.connect(id: text("id"))
        case "reconnect":
            return try await client.reconnect(
                id: text("id"), macAddress: text("macAddress"), millis: number("millis"))
        case "disconnect": await client.disconnect()
        case "unpair": return ["manualStep": try await client.unpair()]
        case "summary": return try await client.summary()
        case "factoryReset": try await client.factoryReset()
        case "history": return try await client.history(days: number("days"))
        case "activity": return try await client.activity()
        case "startMeasurement": try await client.startMeasurement(text("kind"))
        case "stopMeasurement": try await client.stopMeasurement(text("kind"))
        case "setMonitoring":
            return try await client.setMonitoring(
                metric: text("metric"), enabled: flag("enabled"), interval: number("interval"))
        case "armHoldToTalk":
            try client.arm(
                destination: text("destination"), directory: text("directory"),
                streamsAudio: flag("stream"))
        case "disarmHoldToTalk": client.disarm()
        case "voiceHandled": try await client.voiceHandled(destination: text("destination"))
        case "recordings": return try await client.recordings()
        case "stopRecording": return try await client.stopRecording()
        case "downloadOldest":
            return try await client.downloadOldest(directory: text("directory"), delete: flag("delete"))
        case "deleteOldest": return try await client.deleteOldest(id: text("id"))
        case "cancelDownload": try await client.cancelDownload()
        default: throw NotImplemented()
        }
        return nil
    }
}

/// Makes a value ready for Flutter's codec: no nested optionals, typed bytes.
func encoded(_ value: Any) -> Any {
    switch value {
    case let data as Data: return FlutterStandardTypedData(bytes: data)
    case let map as [String: Any?]: return map.mapValues { $0.map(encoded) ?? NSNull() }
    case let list as [Any]: return list.map(encoded)
    default: return value
    }
}
