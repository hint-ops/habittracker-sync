import SwiftUI
import SwiftData

struct LiquidSelfCheckInSheet: View {
    let context: LiquidSelfContext
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var actualVul = 5
    @State private var actualStr = 5
    @State private var actualCon = 5
    @State private var actualFlx = 5
    @State private var reflection = ""
    @State private var mood = 3

    private func sliderView(_ title: String, icon: String, color: Color, value: Binding<Int>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: icon).foregroundStyle(color)
                Text(title).font(.system(size: 13, weight: .semibold))
                Spacer()
                Text("\(value.wrappedValue)").font(.system(size: 13, weight: .bold)).foregroundStyle(color)
            }
            Slider(value: Binding(
                get: { Double(value.wrappedValue) },
                set: { value.wrappedValue = Int($0.rounded()) }
            ), in: 1...10, step: 1)
            .tint(color)
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("文脈") {
                    HStack {
                        Text(context.emoji).font(.system(size: 28))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(context.name).font(.headline)
                            Text(context.intentionNote).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                        }
                    }
                }

                Section("今日の実際の提示") {
                    sliderView("弱み", icon: LiquidBranch.vulnerability.icon, color: LiquidBranch.vulnerability.color, value: $actualVul)
                    sliderView("強み", icon: LiquidBranch.strength.icon, color: LiquidBranch.strength.color, value: $actualStr)
                    sliderView("一貫性", icon: LiquidBranch.consistency.icon, color: LiquidBranch.consistency.color, value: $actualCon)
                    sliderView("柔軟性", icon: LiquidBranch.flexibility.icon, color: LiquidBranch.flexibility.color, value: $actualFlx)
                }

                Section("気分") {
                    Picker("気分", selection: $mood) {
                        Text("😢 1").tag(1)
                        Text("😔 2").tag(2)
                        Text("😐 3").tag(3)
                        Text("🙂 4").tag(4)
                        Text("🤩 5").tag(5)
                    }
                    .pickerStyle(.segmented)
                }

                Section("振り返り") {
                    TextField("今日の気づき...", text: $reflection, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("チェックイン")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        let entry = LiquidSelfEntry(
                            date: Date(),
                            contextID: context.id,
                            contextNameSnapshot: context.name,
                            actualVulnerability: actualVul,
                            actualStrength: actualStr,
                            actualConsistency: actualCon,
                            actualFlexibility: actualFlx,
                            reflection: reflection,
                            mood: mood
                        )
                        modelContext.insert(entry)
                        try? modelContext.save()
                        dismiss()
                    }
                }
            }
        }
    }
}
