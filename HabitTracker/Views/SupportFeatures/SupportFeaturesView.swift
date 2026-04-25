import SwiftUI

struct SupportFeaturesView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab = 0
    
    var body: some View {
        NavigationView {
            VStack {
                Picker("サポート機能", selection: $selectedTab) {
                    Text("学習・読書").tag(0)
                    Text("マインドフルネス").tag(1)
                    Text("食事・栄養").tag(2)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                TabView(selection: $selectedTab) {
                    LearningSupportView()
                        .tag(0)
                    
                    MindfulnessView()
                        .tag(1)
                        
                    MealTrackingView()
                        .tag(2)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            }
            .navigationTitle("サポート機能")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                    }
                }
            }
            .background(Color(.systemBackground).ignoresSafeArea())
        }
    }
}

// MARK: - Learning Support View
struct LearningSupportView: View {
    @State private var isTimerRunning = false
    @State private var timeRemaining = 25 * 60 // 25 minutes default
    @State private var subject = ""
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                GlassCard {
                    VStack(spacing: 20) {
                        Text("ポモドーロタイマー")
                            .font(.headline)
                        
                        Text(timeString(from: timeRemaining))
                            .font(.system(size: 64, weight: .bold, design: .monospaced))
                            .foregroundColor(isTimerRunning ? .orange : .primary)
                        
                        TextField("学習内容（例：英語、プログラミング）", text: $subject)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .padding(.horizontal)
                        
                        HStack(spacing: 20) {
                            Button(action: {
                                isTimerRunning.toggle()
                            }) {
                                Image(systemName: isTimerRunning ? "pause.circle.fill" : "play.circle.fill")
                                    .font(.system(size: 44))
                                    .foregroundColor(isTimerRunning ? .orange : .turquoise)
                            }
                            
                            Button(action: {
                                isTimerRunning = false
                                timeRemaining = 25 * 60
                            }) {
                                Image(systemName: "arrow.clockwise.circle.fill")
                                    .font(.system(size: 44))
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding()
                }
                .padding(.horizontal)
                
                // Add recent learning history here
            }
            .padding(.vertical)
        }
        .onReceive(timer) { _ in
            if isTimerRunning && timeRemaining > 0 {
                timeRemaining -= 1
            } else if isTimerRunning && timeRemaining == 0 {
                isTimerRunning = false
                let impactMed = UIImpactFeedbackGenerator(style: .heavy)
                impactMed.impactOccurred()
                // You can add local notification or sound here
            }
        }
    }
    
    private func timeString(from seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}

// MARK: - Mindfulness View
struct MindfulnessView: View {
    @State private var selectedDuration = 5
    @State private var selectedType: MeditationType = .breathing
    @State private var isMeditating = false
    
    let durations = [3, 5, 10, 15, 20, 30]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                GlassCard {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("瞑想セッション")
                            .font(.headline)
                        
                        Picker("種類", selection: $selectedType) {
                            ForEach(MeditationType.allCases, id: \.self) { type in
                                Text(type.displayName).tag(type)
                            }
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text("時間: \(selectedDuration)分")
                            Slider(value: Binding(
                                get: { Double(selectedDuration) },
                                set: { selectedDuration = Int($0) }
                            ), in: 1...30, step: 1)
                            .tint(.purple)
                        }
                        
                        Button(action: {
                            isMeditating = true
                        }) {
                            HStack {
                                Image(systemName: selectedType.icon)
                                Text("瞑想を始める")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(LinearGradient(colors: [.purple, .blue], startPoint: .leading, endPoint: .trailing))
                            .cornerRadius(12)
                        }
                        .sheet(isPresented: $isMeditating) {
                            MeditationSessionView(duration: selectedDuration, type: selectedType)
                        }
                    }
                    .padding()
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
    }
}

struct MeditationSessionView: View {
    let duration: Int
    let type: MeditationType
    @Environment(\.dismiss) var dismiss
    @State private var timeRemaining: Int
    @State private var isRunning = true
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    init(duration: Int, type: MeditationType) {
        self.duration = duration
        self.type = type
        _timeRemaining = State(initialValue: duration * 60)
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 40) {
                Text(type.displayName)
                    .font(.title)
                    .foregroundColor(.white)
                
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 20)
                        .frame(width: 250, height: 250)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(timeRemaining) / CGFloat(duration * 60))
                        .stroke(Color.purple, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                        .frame(width: 250, height: 250)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 1.0), value: timeRemaining)
                    
                    Text(timeString(from: timeRemaining))
                        .font(.system(size: 48, weight: .thin, design: .monospaced))
                        .foregroundColor(.white)
                }
                
                Button(action: {
                    dismiss()
                }) {
                    Text("終了する")
                        .foregroundColor(.white)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 15)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(25)
                }
            }
        }
        .onReceive(timer) { _ in
            if isRunning && timeRemaining > 0 {
                timeRemaining -= 1
            } else if timeRemaining == 0 {
                isRunning = false
                let impactMed = UIImpactFeedbackGenerator(style: .heavy)
                impactMed.impactOccurred()
                dismiss()
            }
        }
    }
    
    private func timeString(from seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}

// MARK: - Meal Tracking View Placeholder
struct MealTrackingView: View {
    var body: some View {
        VStack {
            Image(systemName: "fork.knife")
                .font(.system(size: 60))
                .foregroundColor(.orange)
                .padding()
            Text("食事・栄養管理機能は\n今後のアップデートで追加予定です")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
        }
    }
}
