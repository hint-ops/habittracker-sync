import SwiftUI
import SwiftData

struct LiquidSelfContextsEditor: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \LiquidSelfContext.sortOrder) private var contexts: [LiquidSelfContext]

    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(contexts) { ctx in
                    NavigationLink { LiquidSelfContextEditor(context: ctx) } label: {
                        HStack {
                            Text(ctx.emoji)
                            Text(ctx.name)
                            Spacer()
                        }
                    }
                }
                .onDelete(perform: delete)
                .onMove(perform: move)
            }
            .navigationTitle("文脈")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    EditButton()
                }
                ToolbarItem(placement: .bottomBar) {
                    Button("追加") { showAdd = true }
                }
            }
            .sheet(isPresented: $showAdd) {
                AddContextSheet()
            }
        }
    }

    private func delete(offsets: IndexSet) {
        for i in offsets {
            modelContext.delete(contexts[i])
        }
        try? modelContext.save()
    }

    private func move(from: IndexSet, to: Int) {
        var items = contexts
        items.move(fromOffsets: from, toOffset: to)
        for (i, item) in items.enumerated() {
            item.sortOrder = i
        }
        try? modelContext.save()
    }
}

struct AddContextSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var emoji = "🌐"
    @State private var note = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("名前", text: $name)
                TextField("絵文字", text: $emoji)
                TextField("意図", text: $note)
            }
            .navigationTitle("文脈を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("追加") {
                        let ctx = LiquidSelfContext(name: name, emoji: emoji, intentionNote: note)
                        modelContext.insert(ctx)
                        try? modelContext.save()
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}
