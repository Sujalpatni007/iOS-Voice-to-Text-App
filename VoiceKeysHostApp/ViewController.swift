//
//  ViewController.swift
//  VoiceKeysHostApp
//
//  Created by Sujal Patni on 26/08/25.
//

import UIKit

final class ViewController: UIViewController {
    
    // MARK: - Properties
    private let textField = UITextField()
    private let saveButton = UIButton(type: .system)
    private let statusLabel = UILabel()
    
    // A stack view to hold the input fields together
    private let inputStack = UIStackView()
    
    // A state variable to track if the key has been saved
    private var isKeySaved = false

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        checkInitialState()
        updateUI(animated: false)
    }

    // MARK: - UI Setup
    private func setupViews() {
        // Use a background color similar to Apple's Settings app
        view.backgroundColor = .systemGroupedBackground
        
        textField.placeholder = "Paste Groq API key here"
        textField.borderStyle = .none
        textField.backgroundColor = .secondarySystemGroupedBackground
        textField.layer.cornerRadius = 8
        // Add a little padding to the text field
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 50))
        textField.leftViewMode = .always
        textField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        
        saveButton.setTitle("Save Key", for: .normal)
        saveButton.addTarget(self, action: #selector(saveKey), for: .touchUpInside)
        saveButton.backgroundColor = .systemBlue
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        saveButton.layer.cornerRadius = 8
        saveButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        
        // Add the text field and button to the input stack
        inputStack.addArrangedSubview(textField)
        inputStack.addArrangedSubview(saveButton)
        inputStack.axis = .vertical
        inputStack.spacing = 20
        inputStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(inputStack)
        
        // Setup the instruction label
        statusLabel.textColor = .secondaryLabel
        statusLabel.numberOfLines = 0
        // 1. Center the text horizontally inside the label
        statusLabel.textAlignment = .center // <-- CHANGED
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(statusLabel)

        // Layout constraints
        NSLayoutConstraint.activate([
            inputStack.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            inputStack.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
            inputStack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            // 2. Center the entire label view in the screen's midpoint
            statusLabel.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            statusLabel.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
            statusLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor) // <-- CHANGED
        ])
    }

    // MARK: - State Management
    private func checkInitialState() {
        // Check if a key is already saved when the app launches
        if let key = Shared.appGroupDefaults.string(forKey: Shared.Keys.apiKey), !key.isEmpty {
            textField.text = key
            isKeySaved = true
        } else {
            isKeySaved = false
        }
    }

    private func updateUI(animated: Bool) {
        let duration = animated ? 0.4 : 0.0
        
        // Animate the transition between the two states
        UIView.animate(withDuration: duration) {
            if self.isKeySaved {
                // If key is saved, hide inputs and show instructions
                self.title = "Setup Instructions"
                self.inputStack.alpha = 0
                self.inputStack.isHidden = true
                
                self.statusLabel.alpha = 1
                self.statusLabel.isHidden = false
                
                let instructions = """
                API Key Saved!
                
                To use the keyboard, please follow these steps:
                
                1. Go to Settings > General > Keyboard
                
                2. Tap 'Keyboards' > 'Add New Keyboard...'
                
                3. Select 'VoiceKeysKeyboard' from the list.
                
                4. Tap on 'VoiceKeysKeyboard' again and turn on 'Allow Full Access'.
                """
                self.statusLabel.text = instructions
            } else {
                // If no key is saved, show the inputs
                self.title = "VoiceKeys – API Key"
                self.inputStack.alpha = 1
                self.inputStack.isHidden = false
                
                self.statusLabel.alpha = 0
                self.statusLabel.isHidden = true
            }
        }
    }

    @objc private func saveKey() {
        guard let key = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !key.isEmpty else {
            return
        }
        
        Shared.appGroupDefaults.set(key, forKey: Shared.Keys.apiKey)
        isKeySaved = true
        
        // Trigger the UI update with an animation
        updateUI(animated: true)
    }
}
