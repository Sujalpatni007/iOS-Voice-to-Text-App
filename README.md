

# Voice-to-Text Keyboard for iOS

This project is a custom iOS keyboard extension created for a technical assessment. The keyboard allows users to record their voice with a simple press-and-hold gesture and uses the Groq Whisper API to transcribe the audio into text.

## Core Features

  - Single-Button Interface: A clean UI with one prominent button for all actions.
  - Press-and-Hold Recording: Audio recording starts when the button is pressed and stops immediately upon release.
  - Whisper API Transcription: The recorded audio is sent to Groq's Whisper API for fast and accurate transcription.
  - Automatic Text Insertion: The transcribed text is automatically inserted at the cursor's current position.
  - User Feedback: The keyboard provides visual and haptic feedback for recording, processing, and completion states.

## Demo Video

https://drive.google.com/file/d/1l1KHTuOL82OXa_B7zmk4ut6Xd-lIQ5e1/view?usp=sharing

## Setup Instructions

To run this project, you will need Xcode and a physical iOS device or the iOS Simulator.

1.  Clone the Repository:
    ```bash
    git clone [URL_to_your_GitHub_repo]
    ```
2.  Open in Xcode: Open the .xcodeproj file in Xcode.
3.  Configure Signing: Select a development team in the "Signing & Capabilities" tab for both the `VoiceKeysHostApp` and `VoiceKeysKeyboard` targets.
4.  Add API Key: Run the `VoiceKeysHostApp` scheme. In the app, paste your Groq API key and save it.
5.  Enable Keyboard: Follow the on-screen instructions or the guide below to enable the keyboard in your device's settings.

## API Key Configuration

This project requires a free API key from Groq.

1.  Go to console.groq.com and sign up.
2.  Navigate to the "API Keys" section and create a new secret key.
3.  Run the `VoiceKeysHostApp` on your device or simulator, paste this key into the text field, and tap "Save".

## Technical Requirements & Assumptions

This project was built to meet the following technical specifications and assumptions:

| Requirement : Implementation / Assumption 
| 
| Supported iOS Version : iOS 14.0+ (as SwiftUI is used for the host app UI) |
| Audio Format : Audio is recorded in AAC (.m4a) format at a 16,000 Hz sample rate (mono) to balance quality and file size. |
| Max Recording Duration : A hard limit of 120 seconds is set to prevent overly large audio files. |
| Network Timeouts : Uses the default URLSession timeout values. |
| Keyboard Layout : The keyboard uses a simple, centered layout that adapts to the available space. |
| API Key Management: The API key is stored in UserDefaults within a shared App Group for simplicity, as recommended for this assessment. For a production app, iOS Keychain would be used. 
