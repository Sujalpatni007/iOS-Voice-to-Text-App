//
//  GroqWhisperClient.swift
//  VoiceKeysKeyboard
//
//  Created by Sujal Patni on 26/08/25.
//

import Foundation

struct GroqWhisperClient {
  enum WhisperModel: String {
    case largeV3Turbo = "whisper-large-v3-turbo"
    case largeV3 = "whisper-large-v3"
  }

  enum APIError: Error, LocalizedError {
    case missingKey, badURL, badResponse, http(Int), decoding, noData
    var errorDescription: String? {
      switch self {
      case .missingKey: return "Groq API key not set."
      case .badURL: return "Invalid API URL."
      case .badResponse: return "Invalid server response."
      case .http(let code): return "HTTP error \(code)."
      case .decoding: return "Failed to decode response."
      case .noData: return "Empty response."
      }
    }
  }

  // Groq Speech-to-Text endpoint (OpenAI-compatible)
  // Docs confirm: https://api.groq.com/openai/v1/audio/transcriptions
  private let endpoint = URL(string: "https://api.groq.com/openai/v1/audio/transcriptions")!

  func transcribe(
    fileURL: URL,
    model: WhisperModel = .largeV3Turbo,
    language: String? = nil,
    prompt: String? = nil,
    responseFormat: String = "json"
  ) async throws -> String {
    guard let apiKey = Shared.appGroupDefaults.string(forKey: Shared.Keys.apiKey), !apiKey.isEmpty
    else { throw APIError.missingKey }

    var request = URLRequest(url: endpoint)
    request.httpMethod = "POST"
    request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

    let boundary = "Boundary-\(UUID().uuidString)"
    request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

    // Build multipart body
    var data = Data()

    func appendFormField(name: String, value: String) {
      data.append("--\(boundary)\r\n".data(using: .utf8)!)
      data.append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".data(using: .utf8)!)
      data.append("\(value)\r\n".data(using: .utf8)!)
    }

    // model
    appendFormField(name: "model", value: model.rawValue)
    // optional fields
    if let language { appendFormField(name: "language", value: language) }
    if let prompt { appendFormField(name: "prompt", value: prompt) }
    appendFormField(name: "response_format", value: responseFormat)

    // file
    let fileData = try Data(contentsOf: fileURL)
    data.append("--\(boundary)\r\n".data(using: .utf8)!)
    data.append("Content-Disposition: form-data; name=\"file\"; filename=\"recording.m4a\"\r\n".data(using: .utf8)!)
    data.append("Content-Type: audio/m4a\r\n\r\n".data(using: .utf8)!)
    data.append(fileData)
    data.append("\r\n".data(using: .utf8)!)

    // close
    data.append("--\(boundary)--\r\n".data(using: .utf8)!)

    // Upload (uses shared container network; requires "Allow Full Access")
    let (respData, resp) = try await URLSession.shared.upload(for: request, from: data)

    guard let http = resp as? HTTPURLResponse else { throw APIError.badResponse }
    guard (200..<300).contains(http.statusCode) else {
      let body = String(data: respData, encoding: .utf8) ?? ""
      throw APIError.http(http.statusCode)
        .adding(userInfo: ["body": body]) // see extension below
    }

    // Response format "json" returns {"text": "..."} at top-level (OpenAI-compatible)
    struct Transcription: Decodable { let text: String? }
    let decoded = try JSONDecoder().decode(Transcription.self, from: respData)
    guard let text = decoded.text, !text.isEmpty else { throw APIError.noData }
    return text
  }
}

private extension Error {
  func adding(userInfo newInfo: [String: Any]) -> NSError {
    let ns = self as NSError
    var merged = ns.userInfo
    newInfo.forEach { merged[$0.key] = $0.value }
    return NSError(domain: ns.domain, code: ns.code, userInfo: merged)
  }
}


