//
//  AudioRecorder.swift
//  VoiceKeysKeyboard
//
//  Created by Sujal Patni on 26/08/25.
//

import AVFoundation

final class AudioRecorder: NSObject {
  private var recorder: AVAudioRecorder?
  private var currentURL: URL?

  func start() throws -> URL {
    let session = AVAudioSession.sharedInstance()
    try session.setCategory(.playAndRecord, mode: .spokenAudio, options: [.duckOthers, .allowBluetooth, .defaultToSpeaker])
    try session.setActive(true, options: .notifyOthersOnDeactivation)

    // File URL
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("recording-\(UUID().uuidString).m4a")
    currentURL = url

    // 16kHz mono AAC keeps size small; Groq will downsample if needed.
    let settings: [String: Any] = [
      AVFormatIDKey: kAudioFormatMPEG4AAC,
      AVSampleRateKey: 16_000,
      AVNumberOfChannelsKey: 1,
      AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
    ]

    let recorder = try AVAudioRecorder(url: url, settings: settings)
    recorder.isMeteringEnabled = true
    recorder.delegate = self
    recorder.prepareToRecord()

    // Hard cap (safety)
    recorder.record(forDuration: Shared.Assumptions.maxRecordingSeconds)
    self.recorder = recorder
    return url
  }

  func stop() -> URL? {
    guard let recorder = recorder else { return nil }
    recorder.stop()
    self.recorder = nil
    return currentURL
  }

  func cancelAndDelete() {
    recorder?.stop()
    if let url = currentURL {
      try? FileManager.default.removeItem(at: url)
    }
    recorder = nil
    currentURL = nil
  }
}

extension AudioRecorder: AVAudioRecorderDelegate {
  func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) { }
}

