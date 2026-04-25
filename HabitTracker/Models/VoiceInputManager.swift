import Foundation
import Speech
import AVFoundation
import Combine

class VoiceInputManager: ObservableObject {
    @Published var isRecording = false
    @Published var transcribedText = ""
    @Published var authorizationStatus: SFSpeechRecognizerAuthorizationStatus = .notDetermined
    @Published var errorMessage: String?
    
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    
    init() {
        speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "ja-JP"))
        checkAuthorizationStatus()
    }
    
    // MARK: - Authorization
    func checkAuthorizationStatus() {
        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            DispatchQueue.main.async {
                self?.authorizationStatus = status
            }
        }
    }
    
    var isAuthorized: Bool {
        return authorizationStatus == .authorized
    }
    
    // MARK: - Recording
    func startRecording() throws {
        guard isAuthorized else {
            throw VoiceError.notAuthorized
        }
        
        guard !audioEngine.isRunning else {
            throw VoiceError.alreadyRecording
        }
        
        // Cancel any existing task
        recognitionTask?.cancel()
        recognitionTask = nil
        
        // Configure audio session
        #if os(iOS)
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        #endif
        
        // Create recognition request
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        
        guard let recognitionRequest = recognitionRequest else {
            throw VoiceError.unableToCreateRequest
        }
        
        recognitionRequest.shouldReportPartialResults = true
        recognitionRequest.requiresOnDeviceRecognition = false
        
        // Start recognition task
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                    self.stopRecording()
                }
                return
            }
            
            if let result = result {
                DispatchQueue.main.async {
                    self.transcribedText = result.bestTranscription.formattedString
                }
                
                if result.isFinal {
                    DispatchQueue.main.async {
                        self.stopRecording()
                    }
                }
            }
        }
        
        // Configure audio engine
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)
        }
        
        audioEngine.prepare()
        try audioEngine.start()
        
        DispatchQueue.main.async {
            self.isRecording = true
        }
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
    
    func clearTranscription() {
        transcribedText = ""
    }
    
    enum VoiceError: Error, LocalizedError {
        case notAuthorized
        case alreadyRecording
        case unableToCreateRequest
        
        var errorDescription: String? {
            switch self {
            case .notAuthorized:
                return "音声認識の許可が必要です。設定アプリで許可してください。"
            case .alreadyRecording:
                return "すでに録音中です"
            case .unableToCreateRequest:
                return "音声認識の準備に失敗しました"
            }
        }
    }
}

// MARK: - Siri Shortcuts Support
struct SiriShortcutManager {
    static let shared = SiriShortcutManager()
    
    func donateHabitCompletionIntent(habitName: String) {
        // Donate intent for habit completion
        // This allows Siri to suggest this action in the future
    }
    
    func donateWorkoutRecordingIntent(workoutType: String) {
        // Donate intent for workout recording
    }
    
    func donateMeditationIntent(duration: Int) {
        // Donate intent for meditation session
    }
}

// MARK: - Voice Command Parser
class VoiceCommandParser {
    static func parseHabitCommand(from text: String) -> HabitCommand? {
        let lowercased = text.lowercased()
        
        // Patterns for habit completion
        let completionPatterns = [
            "(.+)を完了",
            "(.+)を達成",
            "(.+)をした",
            "(.+)をやった",
            "(.+)完了",
        ]
        
        for pattern in completionPatterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: []),
               let match = regex.firstMatch(in: lowercased, options: [], range: NSRange(location: 0, length: lowercased.utf16.count)),
               let range = Range(match.range(at: 1), in: lowercased) {
                let habitName = String(lowercased[range])
                return .completeHabit(name: habitName)
            }
        }
        
        return nil
    }
    
    static func parseWorkoutCommand(from text: String) -> WorkoutCommand? {
        let lowercased = text.lowercased()
        
        // Check for workout types
        let workoutTypes = [
            "ランニング": WorkoutType.running,
            "ジョギング": WorkoutType.running,
            "ウォーキング": WorkoutType.walking,
            "筋トレ": WorkoutType.gym,
            "ヨガ": WorkoutType.yoga,
            "水泳": WorkoutType.swimming,
            "サイクリング": WorkoutType.cycling,
            "自転車": WorkoutType.cycling,
        ]
        
        for (keyword, type) in workoutTypes {
            if lowercased.contains(keyword) {
                // Extract duration if mentioned
                let duration = extractDuration(from: text) ?? 30
                return .recordWorkout(type: type, duration: duration)
            }
        }
        
        return nil
    }
    
    static func parseMeditationCommand(from text: String) -> MeditationCommand? {
        let lowercased = text.lowercased()
        
        if lowercased.contains("瞑想") || lowercased.contains("メディテーション") {
            let duration = extractDuration(from: text) ?? 10
            return .startMeditation(duration: duration)
        }
        
        return nil
    }
    
    private static func extractDuration(from text: String) -> Int? {
        let patterns = [
            "(\\d+)分",
            "(\\d+)分間",
            "(\\d+)ミリ",
        ]
        
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: []),
               let match = regex.firstMatch(in: text, options: [], range: NSRange(location: 0, length: text.utf16.count)),
               let range = Range(match.range(at: 1), in: text) {
                let numberString = String(text[range])
                return Int(numberString)
            }
        }
        
        return nil
    }
}

enum HabitCommand {
    case completeHabit(name: String)
    case addHabit(name: String, emoji: String)
}

enum WorkoutCommand {
    case recordWorkout(type: WorkoutType, duration: Int)
    case recordCalories(Int)
}

enum MeditationCommand {
    case startMeditation(duration: Int)
    case endMeditation
}
