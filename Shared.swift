//
//  Shared.swift
//  VoiceKeysHostApp
//
//  Created by Sujal Patni on 26/08/25.
//

import Foundation

enum Shared {
  // !!! Change this to your real App Group identifier
  static let appGroupId = "group.voicetotext"
  static let appGroupDefaults = UserDefaults(suiteName: appGroupId)!

  enum Keys {
    static let apiKey = "groq_api_key"
  }

  enum Assumptions {
    static let maxRecordingSeconds: TimeInterval = 120 // 2 minutes cap to avoid huge files
  }
}

