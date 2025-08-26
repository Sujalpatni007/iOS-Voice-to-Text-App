//
//  KeyboardViewController.swift
//  VoiceKeysKeyboard
//
//  Created by Sujal Patni on 26/08/25.
//

import UIKit
import AVFoundation

final class KeyboardViewController: UIInputViewController {

    private let recordButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Hold to Speak"
        config.baseBackgroundColor = .systemBlue
        config.baseForegroundColor = .white
        config.cornerStyle = .large
        config.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 20, bottom: 16, trailing: 20)

        let button = UIButton(configuration: config, primaryAction: nil)
        button.titleLabel?.font = .boldSystemFont(ofSize: 18)
        button.layer.cornerRadius = 16
        button.layer.cornerCurve = .continuous
        return button
    }()

  private let statusLabel = UILabel()
  private let activity = UIActivityIndicatorView(style: .medium)
  private let haptics = UIImpactFeedbackGenerator(style: .heavy)

  private let recorder = AudioRecorder()
  private let api = GroqWhisperClient()

  private var currentFileURL: URL?

  override func viewDidLoad() {
    super.viewDidLoad()
    setupUI()
  }

  // MARK: - UI
  private func setupUI() {
    view.backgroundColor = .systemBackground


    // Touch handling: start on down, stop on up (inside/outside)
    recordButton.addTarget(self, action: #selector(touchDown), for: .touchDown)
    recordButton.addTarget(self, action: #selector(touchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel, .touchDragExit])

    statusLabel.textAlignment = .center
    statusLabel.textColor = .secondaryLabel
    statusLabel.numberOfLines = 2
    statusLabel.text = "Idle"

    activity.hidesWhenStopped = true

    let stack = UIStackView(arrangedSubviews: [recordButton, activity, statusLabel])
    stack.axis = .vertical
    stack.spacing = 12
    stack.translatesAutoresizingMaskIntoConstraints = false
    stack.alignment = .center

    view.addSubview(stack)
    NSLayoutConstraint.activate([
      stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
      recordButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 220),
    ])
  }

  // MARK: - Recording

  @objc private func touchDown() {
    // Visual + haptics
    haptics.impactOccurred()
    animateRecording(isRecording: true)
    statusLabel.text = "Recording… Hold to speak"

    // Start recording
    Task { @MainActor in
      do {
        let url = try recorder.start()
        currentFileURL = url
      } catch {
        animateRecording(isRecording: false)
        statusLabel.text = "Mic error: \(error.localizedDescription)"
      }
    }
  }

  @objc private func touchUp() {
    animateRecording(isRecording: false)

    guard let url = recorder.stop() ?? currentFileURL else {
      statusLabel.text = "No audio captured."
      return
    }
    currentFileURL = url

    // Upload + transcribe
    setBusy(true, message: "Processing…")
    Task {
      do {
        let text = try await api.transcribe(
          fileURL: url,
          model: .largeV3Turbo,
          language: nil,
          prompt: nil,
          responseFormat: "json"
        )
        await MainActor.run {
          self.textDocumentProxy.insertText(text)
          self.statusLabel.text = "Inserted ✅"
          self.setBusy(false)
        }
      } catch {
        await MainActor.run {
          self.statusLabel.text = "Failed: \(error.localizedDescription)\nCheck Full Access & API key"
          self.setBusy(false)
        }
      }
      // cleanup temp file
      try? FileManager.default.removeItem(at: url)
      self.currentFileURL = nil
    }
  }

  private func animateRecording(isRecording: Bool) {
    UIView.animate(withDuration: 0.12) {
      self.recordButton.backgroundColor = isRecording ? .systemRed : .systemBlue
      self.recordButton.transform = isRecording ? CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
    }
    if isRecording {
      // subtle pulsing
      let pulse = CABasicAnimation(keyPath: "opacity")
      pulse.fromValue = 1.0
      pulse.toValue = 0.6
      pulse.duration = 0.6
      pulse.autoreverses = true
      pulse.repeatCount = .infinity
      recordButton.layer.add(pulse, forKey: "pulse")
    } else {
      recordButton.layer.removeAnimation(forKey: "pulse")
    }
  }

  private func setBusy(_ busy: Bool, message: String? = nil) {
    if busy { activity.startAnimating() } else { activity.stopAnimating() }
    if let message { statusLabel.text = message }
    recordButton.isEnabled = !busy
    recordButton.alpha = busy ? 0.6 : 1.0
  }
}
