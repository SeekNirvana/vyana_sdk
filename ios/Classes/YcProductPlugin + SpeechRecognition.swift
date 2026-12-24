//
//  YcProductPlugin + SpeechRecognition.swift
//  Pods
//
//  Created by LiuHuiYang on 2023/11/6.
//

import UIKit
import Flutter
import YCProductSDK
import AVFoundation
import Speech
import JL_BLEKit
import JLAudioUnitKit

/**
 What speech recognition reports
    1. State changes: ready, recognizing, recognized, ended, error
                        Progress and error information
    2. Support for different languages
*/

/// Speech recognition manager
private var speechRecognizer: SFSpeechRecognizer?
private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
private var recognitionTask: SFSpeechRecognitionTask?
private var audioEngine: AVAudioEngine?

// MARK: - Speech recognition
extension YcProductPlugin {
    
    
    /// Set the device listeners
    public func setupJLAudioDataObserver() {
        
//        NotificationCenter.default.addObserver(
//            self,
//            selector: #selector(reciveJLAudioStateData(_:)),
//            name: YCProduct.jlAudioRecordStateDidChangeNotification,
//            object: nil
//        )
//        
//        // JieLi watch face switched
//        NotificationCenter.default.addObserver(
//            self,
//            selector: #selector(receiveJLAudioCompleteData(_:)),
//            name: YCProduct.jlAudioRecordResultDidCompleteNotification,
//            object: nil
//        )
    }
    
    
    public func startSpeechRecognition(
        result: @escaping FlutterResult
    ) {
//        YCProduct.startRecord()
//        result(["code": PluginState.succeed,
//                "data": ""]
//        )
        
    }
    
    public func stopSpeechRecognition(
        result: @escaping FlutterResult
    ) {
        
//        YCProduct.stopRecord()
//        result(["code": PluginState.succeed,
//                "data": ""]
//        )
    }
       
    
    @objc private func reciveJLAudioStateData(_ notification: Notification) {
        // 1. Check the data needed (there is a device, and the notification has userInfo)
        guard let info = notification.userInfo as? [String: Any],
              let currentDevice = YCProduct.shared.currentPeripheral else {
            print("JieLi audio state event: no device connected, or the notification has no data")
            return
        }
        
        // 2. Read the recording state from the notification
        let stateString = info["state"] as? String ?? "Unknown"
        eventSink?([
            NativeEventType.deviceJLAudioState: [
                "state" : stateString
            ],
        ])
    }

    // MARK: - JieLi audio result finished
    @objc private func receiveJLAudioCompleteData(_ notification: Notification) {
        // 1. Check the data needed
        guard let info = notification.userInfo as? [String: Any],
              let currentDevice = YCProduct.shared.currentPeripheral else {
            print("JieLi audio result event: no device connected, or the notification has no data")
            return
        }
        
        // 2. Read all the fields of the recording result
        let text = info["text"] as? String ?? "No recognition result"
        let wavFilePath = info["wavFilePath"] as? String ?? "No WAV path"
        let opusFilePath = info["opusFilePath"] as? String ?? "No OPUS path"
        let isDeviceInitiated = info["isDeviceInitiated"] as? Bool ?? false
        let error = info["error"] as? String ?? ""
        
        // 3. Build the event dictionary (same format as the state event, so that Flutter parses both the same way)
        let resultDict: [String: Any] = [
            "text": text,                  // Recognized text
            "wavFilePath": wavFilePath,    // Path of the WAV file
            "opusFilePath": opusFilePath,  // Path of the OPUS file
            "isDeviceInitiated": isDeviceInitiated, // Whether the device triggered it
            "error": error,                // Error information (empty if there was no error)
        ]
        
        // 4. Send the result event to Flutter
        eventSink?([
            NativeEventType.deviceJLAudioComplete: [
                "resultDict" : resultDict
            ],
        ]
        )
    }
}
