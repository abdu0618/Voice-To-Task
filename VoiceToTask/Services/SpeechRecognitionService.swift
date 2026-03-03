
//  Handling voice-to-text using the Speech framework.

import Foundation
import Speech
import AVFoundation

@Observable
final class SpeechRecognitionService {
    private let speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()

    var isRecording = false
    var authorizationStatus: SFSpeechRecognizerAuthorizationStatus = .notDetermined
    var errorMessage: String?
    /// Live preview as the user speaks
    var currentTranscript: String = ""

    private var resultHandler: ((String?) -> Void)?

    init() {
        speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    }

    func requestAuthorization() {
        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            DispatchQueue.main.async {
                self?.authorizationStatus = status
            }
        }
    }

    func startRecording(resultHandler: @escaping (String?) -> Void) {
        self.resultHandler = resultHandler
        currentTranscript = ""

        guard let speechRecognizer = speechRecognizer, speechRecognizer.isAvailable else {
            errorMessage = "Speech recognition is not available."
            resultHandler(nil)
            return
        }

        guard authorizationStatus == .authorized else {
            if authorizationStatus == .notDetermined {
                requestAuthorization()
            }
            errorMessage = "Speech recognition not authorized."
            resultHandler(nil)
            return
        }

        recognitionTask?.cancel()
        recognitionTask = nil

        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            errorMessage = "Audio session error: \(error.localizedDescription)"
            resultHandler(nil)
            return
        }

        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else {
            resultHandler(nil)
            return
        }
        recognitionRequest.shouldReportPartialResults = true

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)
        }

        audioEngine.prepare()
        do {
            try audioEngine.start()
        } catch {
            errorMessage = "Audio engine failed: \(error.localizedDescription)"
            resultHandler(nil)
            return
        }

        isRecording = true
        errorMessage = nil

        recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }
            if let result = result {
                let transcript = result.bestTranscription.formattedString
                DispatchQueue.main.async {
                    self.currentTranscript = transcript
                }
                if result.isFinal {
                    DispatchQueue.main.async {
                        self.stopRecording()
                        self.resultHandler?(transcript.isEmpty ? nil : transcript)
                        self.resultHandler = nil
                    }
                }
            } else if let error = error {
                DispatchQueue.main.async {
                    if self.isRecording {
                        self.stopRecording()
                        self.errorMessage = error.localizedDescription
                        self.resultHandler?(nil)
                        self.resultHandler = nil
                    }
                }
            }
        }
    }

    /// Stops recording and delivers the given text (or current transcript) to the result handler (for "Done" button).
    func stopAndSubmit(with text: String? = nil) {
        guard isRecording else { return }
        stopRecording()
        let toSubmit = (text?.trimmingCharacters(in: .whitespacesAndNewlines)).flatMap { $0.isEmpty ? nil : $0 }
            ?? currentTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
        let final = toSubmit.isEmpty ? nil : toSubmit
        resultHandler?(final)
        resultHandler = nil
        currentTranscript = ""
    }

    func stopRecording() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil
        isRecording = false
    }
}
