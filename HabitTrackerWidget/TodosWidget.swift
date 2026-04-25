import WidgetKit
import SwiftUI

// MARK: - Timeline Entry
struct TodosEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetShared.TodoSnapshot
}

// MARK: - Provider
struct TodosProvider: TimelineProvider {
    func placeholder(in context: Context) -> TodosEntry {
        TodosEntry(date: Date(), snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (TodosEntry) -> Void) {
        completion(TodosEntry(date: Date(), snapshot: WidgetShared.loadTodoSnapshot()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TodosEntry>) -> Void) {
        let entry = TodosEntry(date: Date(), snapshot: WidgetShared.loadTodoSnapshot())
        // Overdue 判定が時刻依存なので、1時間後ごとに更新.
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

// MARK: - Widget
struct TodosWidget: Widget {
    let kind: String = "TodosWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TodosProvider()) { entry in
            TodosWidgetEntryView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(colors: [
                        Color(red: 0.95, green: 0.55, blue: 0.25),
                        Color(red: 0.85, green: 0.30, blue: 0.50)
                    ], startPoint: .topLeading, endPoint: .bottomTrailing)
                }
        }
        .configurationDisplayName("今日のTODO")
        .description("期限切れ・今日の予定・優先度の高いタスクをすぐ確認できます。")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Entry View
struct TodosWidgetEntryView: View {
    var entry: TodosEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall: smallView
        case .systemLarge: largeView
        default: mediumView
        }
    }

    // MARK: Small
    private var smallView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: "checklist").foregroundColor(.white)
                Text("TODO").font(.system(size: 12, weight: .bold)).foregroundColor(.white)
                Spacer()
            }
            Spacer()
            Text("\(entry.snapshot.totalActive)")
                .font(.system(size: 36, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
            Text("アクティブ").font(.caption2).foregroundColor(.white.opacity(0.85))
            HStack(spacing: 8) {
                if entry.snapshot.overdueCount > 0 {
                    badge(icon: "exclamationmark.triangle.fill",
                          text: "\(entry.snapshot.overdueCount)",
                          bg: .red)
                }
                if entry.snapshot.dueTodayCount > 0 {
                    badge(icon: "calendar",
                          text: "\(entry.snapshot.dueTodayCount)",
                          bg: .orange)
                }
            }
        }
    }

    // MARK: Medium
    private var mediumView: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("今日のTODO")
                    .font(.caption.bold()).foregroundColor(.white.opacity(0.85))
                Text("\(entry.snapshot.totalActive)")
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                VStack(alignment: .leading, spacing: 2) {
                    statRow(icon: "exclamationmark.triangle.fill",
                            label: "期限切れ",
                            value: entry.snapshot.overdueCount)
                    statRow(icon: "calendar",
                            label: "今日期限",
                            value: entry.snapshot.dueTodayCount)
                    statRow(icon: "flag.fill",
                            label: "重要",
                            value: entry.snapshot.highPriorityCount)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .leading, spacing: 4) {
                ForEach(entry.snapshot.items.prefix(4)) { item in
                    todoRow(item, compact: true)
                }
                if entry.snapshot.items.isEmpty {
                    Text("TODOはありません🎉")
                        .font(.caption).foregroundColor(.white.opacity(0.85))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: Large
    private var largeView: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("今日のTODO")
                        .font(.caption.bold()).foregroundColor(.white.opacity(0.85))
                    Text("\(entry.snapshot.totalActive) 件")
                        .font(.system(size: 32, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                }
                Spacer()
                HStack(spacing: 6) {
                    if entry.snapshot.overdueCount > 0 {
                        badge(icon: "exclamationmark.triangle.fill",
                              text: "期限切れ \(entry.snapshot.overdueCount)",
                              bg: .red)
                    }
                    badge(icon: "calendar", text: "今日 \(entry.snapshot.dueTodayCount)", bg: .orange)
                }
            }

            Divider().background(Color.white.opacity(0.25))

            VStack(alignment: .leading, spacing: 8) {
                ForEach(entry.snapshot.items.prefix(6)) { item in
                    todoRow(item, compact: false)
                }
                if entry.snapshot.items.isEmpty {
                    VStack(spacing: 6) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                        Text("TODOはありません🎉").foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 20)
                }
            }
        }
    }

    // MARK: - Row builders
    private func todoRow(_ item: WidgetShared.TodoSnapshot.Item, compact: Bool) -> some View {
        HStack(spacing: 6) {
            priorityDot(item.priority)
            Text(item.categoryEmoji).font(.system(size: compact ? 12 : 14))
            Text(item.title)
                .font(.system(size: compact ? 12 : 14, weight: .semibold))
                .foregroundColor(.white)
                .lineLimit(1)
            Spacer(minLength: 4)
            if let due = item.dueDisplay {
                Text(due)
                    .font(.system(size: compact ? 9 : 11, weight: .medium))
                    .foregroundColor(item.isOverdue ? .red : .white.opacity(0.85))
            }
        }
    }

    private func priorityDot(_ priority: String) -> some View {
        let c: Color = priority == "high" ? .red : (priority == "medium" ? .yellow : .white.opacity(0.5))
        return Circle().fill(c).frame(width: 7, height: 7)
    }

    private func badge(icon: String, text: String, bg: Color) -> some View {
        HStack(spacing: 3) {
            Image(systemName: icon).font(.system(size: 9, weight: .bold))
            Text(text).font(.system(size: 10, weight: .bold))
        }
        .foregroundColor(.white)
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(Capsule().fill(bg.opacity(0.9)))
    }

    private func statRow(icon: String, label: String, value: Int) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 10))
            Text(label).font(.system(size: 11))
            Spacer()
            Text("\(value)").font(.system(size: 12, weight: .bold))
        }
        .foregroundColor(.white.opacity(0.9))
    }
}
