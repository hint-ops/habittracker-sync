import SwiftUI
import SwiftData

struct LiquidSelfCoreValuesSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \LiquidSelfCoreValue.priority, order: .reverse) private var values: [LiquidSelfCoreValue]
    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            List {
                Section("芯（不変の価値）") {
                    Text("リキッド自己の芯。文脈が変わっても変わらないコア価値。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                ForEach(values) { v in
                    HStack(spacing: 12) {
                        Text(v.emoji).font(.system(size: 24))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(v.name).font(.headline)
                            if !v.detail.isEmpty {
                                Text(v.detail).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                            }
                        }
                        Spacer()
                        Text("\(v.priority)")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.indigo)
                    }
                }
                .onDelete(perform: delete)
            }
            .navigationTitle("コア価値")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("追加") { showAdd = true }
                }
            }
            .sheet(isPresented: $showAdd) {
                AddCoreValueSheet()
            }
        }
    }

    private func delete(offsets: IndexSet) {
        for i in offsets { modelContext.delete(values[i]) }
        try? modelContext.save()
    }
}

struct AddCoreValueSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var detail = ""
    @State private var emoji = "✨"
    @State private var priority = 3

    var body: some View {
        NavigationStack {
            Form {
                TextField("名前", text: $name)
                TextField("絵文字", text: $emoji)
                TextField("詳細", text: $detail)
                Stepper("優先度 \(priority)", value: $priority, in: 1...5)
            }
            .navigationTitle("コア価値を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("追加") {
                        let v = LiquidSelfCoreValue(name: name, detail: detail, emoji: emoji, priority: priority)
                        modelContext.insert(v)
                        try? modelContext.save()
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}
