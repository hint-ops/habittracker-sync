import SwiftUI
import SwiftData

struct LiquidSelfContextEditor: View {
    let context: LiquidSelfContext
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    private func sliderRow(_ branch: LiquidBranch, value: Binding<Int>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: branch.icon).foregroundStyle(branch.color)
                Text(branch.displayName).font(.system(size: 13, weight: .semibold))
                Spacer()
                Text(branch.shortDescription).font(.caption).foregroundStyle(.secondary)
            }
            HStack {
                Slider(
                    value: Binding(
                        get: { Double(value.wrappedValue) },
                        set: { value.wrappedValue = Int($0.rounded()) }
                    ),
                    in: 1...10, step: 1
                )
                .tint(branch.color)
                Text("\(value.wrappedValue)")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(branch.color)
                    .frame(width: 24)
            }
        }
    }

    var body: some View {
        Form {
            Section("基本情報") {
                TextField("名前", text: Binding(
                    get: { context.name },
                    set: { context.name = $0 }
                ))
                TextField("絵文字", text: Binding(
                    get: { context.emoji },
                    set: { context.emoji = $0 }
                ))
                TextField("意図", text: Binding(
                    get: { context.intentionNote },
                    set: { context.intentionNote = $0 }
                ))
            }
            Section("目標バランス (1〜10)") {
                sliderRow(.vulnerability, value: Binding(
                    get: { context.targetVulnerability },
                    set: { context.targetVulnerability = $0 }
                ))
                sliderRow(.strength, value: Binding(
                    get: { context.targetStrength },
                    set: { context.targetStrength = $0 }
                ))
                sliderRow(.consistency, value: Binding(
                    get: { context.targetConsistency },
                    set: { context.targetConsistency = $0 }
                ))
                sliderRow(.flexibility, value: Binding(
                    get: { context.targetFlexibility },
                    set: { context.targetFlexibility = $0 }
                ))
            }
        }
        .navigationTitle(context.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("完了") {
                    try? modelContext.save()
                    dismiss()
                }
            }
        }
    }
}
