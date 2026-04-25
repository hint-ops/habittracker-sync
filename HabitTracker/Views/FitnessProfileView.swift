import SwiftUI

// MARK: - Fitness Profile Editor
struct FitnessProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var store = FitnessProfileStore.shared

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        statBadge("BMR", "\(store.profile.bmr)", "kcal/日", color: .orange)
                        Divider().frame(height: 40)
                        statBadge("BMI", String(format: "%.1f", store.profile.bmi), bmiLabel, color: .blue)
                    }
                    .listRowBackground(Color.clear)
                }

                Section("基本情報") {
                    Picker("性別", selection: $store.profile.sex) {
                        ForEach(FitnessProfile.Sex.allCases, id: \.self) { s in
                            Text(s.displayName).tag(s)
                        }
                    }
                    HStack {
                        Text("年齢")
                        Spacer()
                        Stepper("\(store.profile.age) 歳", value: $store.profile.age, in: 10...100)
                    }
                    HStack {
                        Text("身長 (cm)")
                        Spacer()
                        TextField("165", value: $store.profile.heightCm, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    HStack {
                        Text("体重 (kg)")
                        Spacer()
                        TextField("60", value: $store.profile.weightKg, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                }

                Section("フィットネスレベル") {
                    Picker("現在のレベル", selection: $store.profile.fitnessLevel) {
                        ForEach(WorkoutDifficulty.allCases, id: \.self) { d in
                            Text(d.displayName).tag(d)
                        }
                    }
                    .pickerStyle(.segmented)
                    Text(levelDescription)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Section("目標") {
                    Picker("主な目標", selection: $store.profile.primaryGoal) {
                        ForEach(WorkoutGoal.allCases, id: \.self) { g in
                            Text(g.displayName).tag(g)
                        }
                    }
                    Stepper("週 \(store.profile.weeklyTargetDays) 回",
                            value: $store.profile.weeklyTargetDays, in: 1...7)
                }

                Section {
                    ForEach(ExerciseInfo.Equipment.allCases, id: \.self) { e in
                        Toggle(isOn: Binding(
                            get: { store.profile.availableEquipment.contains(e) },
                            set: { newVal in
                                if newVal {
                                    if !store.profile.availableEquipment.contains(e) {
                                        store.profile.availableEquipment.append(e)
                                    }
                                } else {
                                    store.profile.availableEquipment.removeAll { $0 == e }
                                }
                            }
                        )) {
                            Label(e.displayName, systemImage: e.icon)
                        }
                    }
                } header: {
                    Text("使える器具")
                } footer: {
                    Text("あなたが持っている器具に合わせてエクササイズを推薦します。")
                }
            }
            .navigationTitle("フィットネスプロフィール")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        store.save()
                        dismiss()
                    }.fontWeight(.bold)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
            }
        }
    }

    private var levelDescription: String {
        switch store.profile.fitnessLevel {
        case .beginner: return "運動経験が少なめ。基礎的な動作と自重トレから始めましょう。"
        case .intermediate: return "フォームは身についている。より重い負荷やPPL分割が可能。"
        case .advanced: return "上級者向け。デッドリフト、ハードHIITなど高強度メニューに挑戦。"
        }
    }

    private var bmiLabel: String {
        let v = store.profile.bmi
        if v < 18.5 { return "低体重" }
        if v < 25 { return "標準" }
        if v < 30 { return "肥満度1" }
        return "肥満度2+"
    }

    private func statBadge(_ title: String, _ value: String, _ unit: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.system(size: 11, weight: .semibold)).foregroundColor(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value).font(.system(size: 22, weight: .bold, design: .rounded)).foregroundColor(color)
                Text(unit).font(.system(size: 10)).foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
