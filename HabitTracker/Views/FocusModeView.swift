import SwiftUI
import Combine

struct FocusModeView: View {
    @StateObject private var viewModel = FocusModeViewModel()
    @State private var showAddTaskSheet = false
    @State private var newTaskName = ""
    @State private var showSessionCompleteSheet = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                viewModel.timerState.color.opacity(0.1)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Timer Display
                        TimerDisplaySection(viewModel: viewModel)
                        
                        // Task Selector
                        TaskSelectorSection(viewModel: viewModel)
                        
                        // Duration Selector
                        DurationSelectorSection(viewModel: viewModel)
                        
                        // Controls
                        TimerControlsSection(viewModel: viewModel)
                        
                        // Stats
                        StatsSection(viewModel: viewModel)
                        
                        // Settings
                        SettingsSection(viewModel: viewModel)
                        
                        Spacer(minLength: 40)
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("集中モード")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showAddTaskSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddTaskSheet) {
                AddTaskSheet(viewModel: viewModel, isPresented: $showAddTaskSheet)
            }
            .sheet(isPresented: $showSessionCompleteSheet) {
                SessionCompleteSheet(viewModel: viewModel)
            }
        }
    }
}

struct TimerDisplaySection: View {
    @ObservedObject var viewModel: FocusModeViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            // Status badge
            Text(viewModel.timerState.displayName)
                .font(.headline)
                .foregroundColor(viewModel.timerState.color)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(viewModel.timerState.color.opacity(0.15))
                .cornerRadius(20)
            
            // Timer
            ZStack {
                // Progress ring
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 12)
                    .frame(width: 280, height: 280)
                
                Circle()
                    .trim(from: 0, to: viewModel.timerState == .break ? viewModel.breakProgress : viewModel.progress)
                    .stroke(
                        viewModel.timerState == .break ? Color.green : Color.turquoise,
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .frame(width: 280, height: 280)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1), value: viewModel.timerState == .break ? viewModel.breakProgress : viewModel.progress)
                
                // Time display
                VStack(spacing: 8) {
                    Text(viewModel.timerState == .break ? viewModel.formattedBreakTime : viewModel.formattedTime)
                        .font(.system(size: 72, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    if viewModel.timerState == .break {
                        Text("休憩中 ☕️")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    } else if let task = viewModel.selectedTask {
                        Text("\(task.emoji) \(task.name)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(.top, 20)
    }
}

struct TaskSelectorSection: View {
    @ObservedObject var viewModel: FocusModeViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("タスクを選択")
                .font(.headline)
                .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.tasks) { task in
                        TaskChip(
                            task: task,
                            isSelected: viewModel.selectedTask?.id == task.id
                        ) {
                            viewModel.selectTask(task)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

struct TaskChip: View {
    let task: FocusTask
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(task.emoji)
                    .font(.system(size: 20))
                Text(task.name)
                    .font(.system(size: 15, weight: isSelected ? .semibold : .regular))
            }
            .foregroundColor(isSelected ? .white : task.category.color)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(isSelected ? task.category.color : task.category.color.opacity(0.15))
            .cornerRadius(25)
        }
    }
}

struct DurationSelectorSection: View {
    @ObservedObject var viewModel: FocusModeViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("集中時間")
                .font(.headline)
                .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.availableDurations) { duration in
                        DurationChip(
                            duration: duration,
                            isSelected: viewModel.selectedDuration.id == duration.id
                        ) {
                            if viewModel.timerState == .idle {
                                viewModel.selectedDuration = duration
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

struct DurationChip: View {
    let duration: FocusDuration
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(duration.name)
                    .font(.system(size: 14, weight: isSelected ? .semibold : .medium))
                Text(duration.description)
                    .font(.caption2)
            }
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(width: 100)
            .background(isSelected ? Color.turquoise : Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
    }
}

struct TimerControlsSection: View {
    @ObservedObject var viewModel: FocusModeViewModel
    
    var body: some View {
        HStack(spacing: 30) {
            // Stop button
            Button(action: { viewModel.stopFocus() }) {
                Image(systemName: "stop.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.white)
                    .frame(width: 60, height: 60)
                    .background(Color.red.opacity(0.8))
                    .clipShape(Circle())
            }
            .disabled(viewModel.timerState == .idle)
            .opacity(viewModel.timerState == .idle ? 0.5 : 1)
            
            // Play/Pause button
            Button(action: {
                if viewModel.timerState == .focusing || viewModel.timerState == .break {
                    viewModel.pauseFocus()
                } else {
                    viewModel.startFocus()
                }
            }) {
                Image(systemName: viewModel.timerState == .focusing || viewModel.timerState == .break ? "pause.fill" : "play.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.white)
                    .frame(width: 80, height: 80)
                    .background(
                        LinearGradient(
                            colors: [.turquoise, .orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(Circle())
                    .shadow(color: .turquoise.opacity(0.4), radius: 15, x: 0, y: 8)
            }
            
            // Skip button (only during break)
            if viewModel.timerState == .break {
                Button(action: { viewModel.skipBreak() }) {
                    Image(systemName: "forward.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                        .frame(width: 50, height: 50)
                        .background(Color.green)
                        .clipShape(Circle())
                }
            }
        }
    }
}

struct StatsSection: View {
    @ObservedObject var viewModel: FocusModeViewModel
    
    var body: some View {
        HStack(spacing: 20) {
            FocusStatCard(
                title: "本日の集中",
                value: viewModel.formattedTotalFocusTime,
                icon: "clock.fill",
                color: .turquoise
            )
            
            FocusStatCard(
                title: "完了セッション",
                value: "\(viewModel.sessionsCompletedToday)",
                icon: "checkmark.circle.fill",
                color: .progressGreen
            )
        }
        .padding(.horizontal)
    }
}

struct FocusStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
}

struct SettingsSection: View {
    @ObservedObject var viewModel: FocusModeViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("設定")
                .font(.headline)
                .padding(.horizontal)
            
            VStack(spacing: 0) {
                Toggle(isOn: $viewModel.isSoundEnabled) {
                    HStack {
                        Image(systemName: "speaker.wave.2.fill")
                            .foregroundColor(.turquoise)
                        Text("完了音")
                    }
                }
                .padding()
                
                Divider()
                    .padding(.leading)
                
                Toggle(isOn: $viewModel.isDNDEnabled) {
                    HStack {
                        Image(systemName: "moon.fill")
                            .foregroundColor(.indigo)
                        Text("おやすみモード（通知遮断）")
                    }
                }
                .padding()
            }
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .padding(.horizontal)
        }
    }
}

struct AddTaskSheet: View {
    @ObservedObject var viewModel: FocusModeViewModel
    @Binding var isPresented: Bool
    @State private var taskName = ""
    @State private var selectedCategory: FocusCategory = .work
    @State private var selectedEmoji = "📚"
    
    let emojis = ["📚", "💼", "🧘", "🎨", "🏃", "💻", "🎵", "✍️", "🔬", "🌱"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("タスク名")) {
                    TextField("タスク名を入力", text: $taskName)
                }
                
                Section(header: Text("カテゴリー")) {
                    Picker("カテゴリー", selection: $selectedCategory) {
                        ForEach(FocusCategory.allCases, id: \.self) { category in
                            Label(category.displayName, systemImage: category.icon)
                                .tag(category)
                        }
                    }
                    .pickerStyle(.inline)
                }
                
                Section(header: Text("アイコン")) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 20) {
                        ForEach(emojis, id: \.self) { emoji in
                            Text(emoji)
                                .font(.system(size: 32))
                                .padding(8)
                                .background(selectedEmoji == emoji ? Color.turquoise.opacity(0.3) : Color.clear)
                                .cornerRadius(8)
                                .onTapGesture {
                                    selectedEmoji = emoji
                                }
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("新しいタスク")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("追加") {
                        if !taskName.isEmpty {
                            viewModel.addTask(name: taskName, emoji: selectedEmoji, category: selectedCategory)
                            isPresented = false
                        }
                    }
                    .disabled(taskName.isEmpty)
                }
            }
        }
    }
}

struct SessionCompleteSheet: View {
    @ObservedObject var viewModel: FocusModeViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Celebration animation
            Text("🎉")
                .font(.system(size: 100))
            
            Text("セッション完了！")
                .font(.title.bold())
            
            VStack(spacing: 12) {
                Text("\(viewModel.selectedDuration.name)の集中を完了しました")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 8) {
                    Text("🎯")
                    Text(viewModel.selectedTask?.name ?? "集中")
                }
                .font(.headline)
                .padding()
                .background(Color.turquoise.opacity(0.1))
                .cornerRadius(12)
            }
            
            Spacer()
            
            Button(action: { dismiss() }) {
                Text("閉じる")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.turquoise)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
            
            Spacer()
        }
    }
}

// MARK: - Supporting Views
struct FocusModeView_Previews: PreviewProvider {
    static var previews: some View {
        FocusModeView()
    }
}
