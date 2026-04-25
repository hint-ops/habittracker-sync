import SwiftUI

struct VoiceInputButton: View {
    @StateObject private var voiceManager = VoiceInputManager()
    @State private var showVoiceSheet = false
    var onTranscriptionComplete: (String) -> Void
    var placeholder: String = "音声で入力..."
    
    var body: some View {
        Button(action: { showVoiceSheet = true }) {
            HStack(spacing: 8) {
                Image(systemName: "mic.fill")
                    .font(.system(size: 16, weight: .semibold))
                Text(placeholder)
                    .font(.system(size: 16, weight: .medium))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                LinearGradient(
                    colors: [.purple, .pink],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(25)
            .shadow(color: .purple.opacity(0.3), radius: 10, x: 0, y: 4)
        }
        .sheet(isPresented: $showVoiceSheet) {
            VoiceInputSheet(
                voiceManager: voiceManager,
                onComplete: { text in
                    onTranscriptionComplete(text)
                    showVoiceSheet = false
                }
            )
        }
    }
}

struct VoiceInputSheet: View {
    @ObservedObject var voiceManager: VoiceInputManager
    var onComplete: (String) -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Spacer()
                
                // Voice visualization
                VoiceWaveformView(isRecording: voiceManager.isRecording)
                    .frame(height: 100)
                
                // Status text
                Text(voiceManager.isRecording ? "聞いています..." : "タップして話す")
                    .font(.title2)
                    .foregroundColor(.secondary)
                
                // Transcribed text
                if !voiceManager.transcribedText.isEmpty {
                    ScrollView {
                        Text(voiceManager.transcribedText)
                            .font(.system(size: 20))
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }
                
                Spacer()
                
                // Control buttons
                HStack(spacing: 40) {
                    // Clear button
                    if !voiceManager.transcribedText.isEmpty {
                        Button(action: { voiceManager.clearTranscription() }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                        }
                    }
                    
                    // Record button
                    Button(action: toggleRecording) {
                        ZStack {
                            Circle()
                                .fill(voiceManager.isRecording ? Color.red : Color.purple)
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: voiceManager.isRecording ? "stop.fill" : "mic.fill")
                                .font(.system(size: 32))
                                .foregroundColor(.white)
                        }
                    }
                    
                    // Done button
                    if !voiceManager.transcribedText.isEmpty {
                        Button(action: { onComplete(voiceManager.transcribedText) }) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.green)
                        }
                    }
                }
                .padding(.bottom, 50)
            }
            .navigationTitle("音声入力")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        voiceManager.stopRecording()
                        dismiss()
                    }
                }
            }
            .alert("エラー", isPresented: .constant(voiceManager.errorMessage != nil)) {
                Button("OK") { voiceManager.errorMessage = nil }
            } message: {
                Text(voiceManager.errorMessage ?? "")
            }
        }
    }
    
    private func toggleRecording() {
        if voiceManager.isRecording {
            voiceManager.stopRecording()
        } else {
            do {
                try voiceManager.startRecording()
            } catch {
                voiceManager.errorMessage = error.localizedDescription
            }
        }
    }
}

struct VoiceWaveformView: View {
    let isRecording: Bool
    @State private var phase: Double = 0
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Static circle when not recording
                if !isRecording {
                    Image(systemName: "mic.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.purple.opacity(0.3))
                }
                
                // Animated waveform when recording
                if isRecording {
                    ForEach(0..<3) { i in
                        Circle()
                            .stroke(Color.purple.opacity(0.6 - Double(i) * 0.15), lineWidth: 2)
                            .frame(width: 100 + CGFloat(i) * 40 + CGFloat(sin(phase + Double(i)) * 20))
                            .animation(
                                Animation.easeInOut(duration: 1)
                                    .repeatForever(autoreverses: true)
                                    .delay(Double(i) * 0.2),
                                value: phase
                            )
                    }
                    
                    Circle()
                        .fill(Color.purple)
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: "mic.fill")
                        .font(.system(size: 36))
                        .foregroundColor(.white)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .onAppear {
            if isRecording {
                withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                    phase = .pi * 2
                }
            }
        }
        .onChange(of: isRecording) { _, newValue in
            if newValue {
                withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                    phase = .pi * 2
                }
            } else {
                phase = 0
            }
        }
    }
}

// MARK: - Voice Command Handler View Modifier
struct VoiceCommandHandler: ViewModifier {
    @StateObject private var voiceManager = VoiceInputManager()
    @State private var showVoiceCommandSheet = false
    var onHabitCommand: ((HabitCommand) -> Void)?
    var onWorkoutCommand: ((WorkoutCommand) -> Void)?
    var onMeditationCommand: ((MeditationCommand) -> Void)?
    
    func body(content: Content) -> some View {
        content
            .overlay(
                Button(action: { showVoiceCommandSheet = true }) {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 56, height: 56)
                        .background(
                            LinearGradient(
                                colors: [.purple, .pink],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(Circle())
                        .shadow(color: .purple.opacity(0.4), radius: 10, x: 0, y: 5)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 100),
                alignment: .bottomTrailing
            )
            .sheet(isPresented: $showVoiceCommandSheet) {
                VoiceCommandSheet(
                    voiceManager: voiceManager,
                    onCommandRecognized: handleCommand
                )
            }
    }
    
    private func handleCommand(_ text: String) {
        // Try to parse as habit command
        if let habitCommand = VoiceCommandParser.parseHabitCommand(from: text) {
            onHabitCommand?(habitCommand)
            return
        }
        
        // Try to parse as workout command
        if let workoutCommand = VoiceCommandParser.parseWorkoutCommand(from: text) {
            onWorkoutCommand?(workoutCommand)
            return
        }
        
        // Try to parse as meditation command
        if let meditationCommand = VoiceCommandParser.parseMeditationCommand(from: text) {
            onMeditationCommand?(meditationCommand)
            return
        }
    }
}

extension View {
    func voiceCommandHandler(
        onHabit: ((HabitCommand) -> Void)? = nil,
        onWorkout: ((WorkoutCommand) -> Void)? = nil,
        onMeditation: ((MeditationCommand) -> Void)? = nil
    ) -> some View {
        modifier(VoiceCommandHandler(
            onHabitCommand: onHabit,
            onWorkoutCommand: onWorkout,
            onMeditationCommand: onMeditation
        ))
    }
}

struct VoiceCommandSheet: View {
    @ObservedObject var voiceManager: VoiceInputManager
    var onCommandRecognized: (String) -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("音声コマンド")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                // Example commands
                VStack(alignment: .leading, spacing: 8) {
                    Label("「水を飲むを完了」", systemImage: "checkmark.circle")
                    .font(.caption)
                    Label("「ランニング30分」", systemImage: "figure.run")
                    .font(.caption)
                    Label("「瞑想10分」", systemImage: "brain.head.profile")
                    .font(.caption)
                }
                .foregroundColor(.secondary)
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
                
                Spacer()
                
                // Voice visualization
                VoiceWaveformView(isRecording: voiceManager.isRecording)
                    .frame(height: 150)
                
                // Record button
                Button(action: toggleRecording) {
                    ZStack {
                        Circle()
                            .fill(voiceManager.isRecording ? Color.red : Color.purple)
                            .frame(width: 80, height: 80)
                        
                        Image(systemName: voiceManager.isRecording ? "stop.fill" : "mic.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.white)
                    }
                }
                
                // Transcribed text
                if !voiceManager.transcribedText.isEmpty {
                    Text("認識: \"\(voiceManager.transcribedText)\"")
                        .font(.subheadline)
                        .foregroundColor(.primary)
                        .padding()
                        .multilineTextAlignment(.center)
                    
                    Button("実行") {
                        onCommandRecognized(voiceManager.transcribedText)
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.purple)
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("音声コマンド")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") {
                        voiceManager.stopRecording()
                        dismiss()
                    }
                }
            }
            .onDisappear {
                voiceManager.stopRecording()
            }
        }
    }
    
    private func toggleRecording() {
        if voiceManager.isRecording {
            voiceManager.stopRecording()
        } else {
            do {
                try voiceManager.startRecording()
            } catch {
                // Handle error
            }
        }
    }
}
