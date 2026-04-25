import SwiftUI

struct BathRoutineView: View {
    @StateObject private var bathVM = BathViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var currentStep = 0
    @State private var stretchTimerRunning = false
    @State private var stretchStartTime: Date?
    @State private var stretchSeconds = 0
    @State private var showBathView = false
    @State private var preBathChecks: Set<String> = []
    @State private var postBathChecks: Set<String> = []

    private var preBathExercises: [ExerciseInfo] {
        StretchPresets.preBath.exerciseIDs.compactMap { id in
            ExerciseLibrary.all.first { $0.id == id }
        }
    }

    private var postBathExercises: [ExerciseInfo] {
        StretchPresets.postBath.exerciseIDs.compactMap { id in
            ExerciseLibrary.all.first { $0.id == id }
        }
    }

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    private let steps = [
        BathRoutineStep(title: "筋トレ完了チェック", icon: "dumbbell.fill", color: .orange, description: "今日の筋トレは済ませましたか？"),
        BathRoutineStep(title: "お風呂前の柔軟", icon: "figure.walk", color: .green, description: "筋肉をほぐしてから入浴すると回復効果が高まります"),
        BathRoutineStep(title: "お風呂", icon: "drop.fill", color: .blue, description: "目標時間 \(BathViewModel().idealBathTimeFormatted)までに入浴しましょう"),
        BathRoutineStep(title: "お風呂上がりの柔軟", icon: "figure.mind.and.body", color: .purple, description: "温まった体でストレッチすると柔軟性がアップします")
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    progressHeader
                    
                    ForEach(0..<steps.count, id: \.self) { index in
                        stepCard(index: index)
                    }
                    
                    if currentStep >= steps.count {
                        completionCard
                    }
                    
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("夜のルーチン")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .sheet(isPresented: $showBathView) {
                BathView()
            }
            .onReceive(timer) { _ in
                if stretchTimerRunning, let start = stretchStartTime {
                    stretchSeconds = Int(Date().timeIntervalSince(start))
                }
            }
        }
    }
    
    private var progressHeader: some View {
        VStack(spacing: 12) {
            Text("筋トレ → 柔軟 → お風呂 → 柔軟")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
            
            HStack(spacing: 8) {
                ForEach(0..<steps.count, id: \.self) { index in
                    Circle()
                        .fill(index < currentStep ? steps[index].color : (index == currentStep ? steps[index].color.opacity(0.5) : Color.gray.opacity(0.2)))
                        .frame(width: 12, height: 12)
                        .overlay(
                            index < currentStep ?
                            Image(systemName: "checkmark")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.white)
                            : nil
                        )
                }
            }
            
            if currentStep < steps.count {
                Text("ステップ \(currentStep + 1) / \(steps.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
    
    private func stepCard(index: Int) -> some View {
        let step = steps[index]
        let isActive = index == currentStep
        let isDone = index < currentStep
        
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(isDone ? step.color : (isActive ? step.color.opacity(0.2) : Color.gray.opacity(0.1)))
                        .frame(width: 44, height: 44)
                    
                    if isDone {
                        Image(systemName: "checkmark")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: step.icon)
                            .font(.system(size: 18))
                            .foregroundColor(isActive ? step.color : .gray)
                    }
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(step.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(isActive || isDone ? .primary : .secondary)
                    Text(step.description)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
            }
            
            if isActive {
                activeStepContent(index: index)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(isActive ? step.color.opacity(0.3) : Color.clear, lineWidth: 2)
                )
        )
        .opacity(isDone ? 0.7 : 1.0)
    }
    
    @ViewBuilder
    private func activeStepContent(index: Int) -> some View {
        switch index {
        case 0:
            HStack(spacing: 12) {
                Button {
                    currentStep += 1
                } label: {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("筋トレ完了")
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Color.orange))
                }
                
                Button {
                    currentStep += 1
                } label: {
                    Text("スキップ")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Color(.tertiarySystemFill)))
                }
            }
            .padding(.top, 4)
            
        case 1:
            VStack(spacing: 12) {
                // Stretch guide
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Image(systemName: "list.bullet.rectangle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.green)
                        Text("お風呂前ストレッチ（\(preBathExercises.count)種目）")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(preBathChecks.count)/\(preBathExercises.count)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.green)
                    }
                    ForEach(preBathExercises) { ex in
                        let done = preBathChecks.contains(ex.id)
                        Button {
                            if done {
                                preBathChecks.remove(ex.id)
                            } else {
                                preBathChecks.insert(ex.id)
                            }
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 16))
                                    .foregroundColor(done ? .green : .gray.opacity(0.4))
                                Text(ex.name)
                                    .font(.system(size: 13))
                                    .foregroundColor(done ? .secondary : .primary)
                                    .strikethrough(done)
                                Spacer()
                                Text("\(ex.defaultDurationSeconds ?? 30)秒")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 4)

                Divider()

                if stretchTimerRunning {
                    Text("\(stretchSeconds / 60)分 \(stretchSeconds % 60)秒")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.green)

                    Button {
                        stretchTimerRunning = false
                        stretchStartTime = nil
                        stretchSeconds = 0
                        currentStep += 1
                    } label: {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("柔軟完了")
                        }
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color.green))
                    }
                } else {
                    Button {
                        stretchTimerRunning = true
                        stretchStartTime = Date()
                    } label: {
                        HStack {
                            Image(systemName: "play.fill")
                            Text(preBathChecks.count == preBathExercises.count ? "もう1セット開始" : "柔軟タイマー開始")
                        }
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color.green))
                    }
                }
            }
            .padding(.top, 4)
            
        case 2:
            VStack(spacing: 10) {
                if bathVM.isBathing {
                    HStack {
                        Image(systemName: "drop.fill")
                            .foregroundColor(.blue)
                        Text("入浴中… \(bathVM.elapsedBathTime)")
                            .font(.system(size: 15, weight: .medium))
                    }
                    
                    Button {
                        bathVM.showFinishSheet = true
                    } label: {
                        Text("お風呂上がり")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Capsule().fill(Color.blue))
                    }
                } else {
                    Button {
                        bathVM.startBathTimer()
                    } label: {
                        HStack {
                            Image(systemName: "drop.fill")
                            Text("入浴タイマー開始")
                        }
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color.blue))
                    }
                }
                
                Button {
                    showBathView = true
                } label: {
                    Text("お風呂記録画面を開く")
                        .font(.system(size: 13))
                        .foregroundColor(.blue)
                }
                .padding(.top, 4)
            }
            .padding(.top, 4)
            .sheet(isPresented: $bathVM.showFinishSheet) {
                FinishBathSheet(viewModel: bathVM)
                    .onDisappear {
                        if !bathVM.isBathing {
                            currentStep += 1
                        }
                    }
            }
            
        case 3:
            VStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Image(systemName: "list.bullet.rectangle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.purple)
                        Text("お風呂上がりストレッチ（\(postBathExercises.count)種目）")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(postBathChecks.count)/\(postBathExercises.count)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.purple)
                    }
                    ForEach(postBathExercises) { ex in
                        let done = postBathChecks.contains(ex.id)
                        Button {
                            if done {
                                postBathChecks.remove(ex.id)
                            } else {
                                postBathChecks.insert(ex.id)
                            }
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 16))
                                    .foregroundColor(done ? .purple : .gray.opacity(0.4))
                                Text(ex.name)
                                    .font(.system(size: 13))
                                    .foregroundColor(done ? .secondary : .primary)
                                    .strikethrough(done)
                                Spacer()
                                Text("\(ex.defaultDurationSeconds ?? 30)秒")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 4)

                Divider()

                if stretchTimerRunning {
                    Text("\(stretchSeconds / 60)分 \(stretchSeconds % 60)秒")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.purple)

                    Button {
                        stretchTimerRunning = false
                        stretchStartTime = nil
                        stretchSeconds = 0
                        currentStep += 1
                    } label: {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("ルーチン完了")
                        }
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color.purple))
                    }
                } else {
                    Button {
                        stretchTimerRunning = true
                        stretchStartTime = Date()
                    } label: {
                        HStack {
                            Image(systemName: "play.fill")
                            Text(postBathChecks.count == postBathExercises.count ? "もう1セット開始" : "柔軟タイマー開始")
                        }
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color.purple))
                    }
                }
            }
            .padding(.top, 4)
            
        default:
            EmptyView()
        }
    }
    
    private var completionCard: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 50))
                .foregroundColor(.green)
            
            Text("ルーチン完了！")
                .font(.system(size: 22, weight: .bold))
            
            Text("筋トレ → 柔軟 → お風呂 → 柔軟\n完璧なリカバリールーチンです 👏")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button {
                dismiss()
            } label: {
                Text("閉じる")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(Color.green))
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .green.opacity(0.1), radius: 12, y: 4)
        )
    }
}

private struct BathRoutineStep {
    let title: String
    let icon: String
    let color: Color
    let description: String
}
