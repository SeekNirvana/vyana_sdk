import Foundation

/// Off unless the app is started with VYANA_SVARA_LOG=1 in its environment, which
/// only a Mac with the iPhone attached can do. This SDK's own lines never have
/// health values; those of the vendor's library are passed on as they are.
private let isLogging = ProcessInfo.processInfo.environment["VYANA_SVARA_LOG"] == "1"

func ringLog(_ text: @autoclosure () -> String) {
    if isLogging { NSLog("%@", "[svara] " + text()) }
}

/// The name and number of a Bluetooth error, or "no error".
func logged(_ error: Error?) -> String {
    guard let error = error as NSError? else { return "no error" }
    return "\(error.domain) \(error.code): \(error.localizedDescription)"
}

func logged(_ command: Int) -> String { "0x" + String(command, radix: 16) }
