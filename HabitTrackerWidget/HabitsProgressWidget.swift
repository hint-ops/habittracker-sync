import WidgetKit
import SwiftUI

// MARK: - Timeline Entry
struct HabitsEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetShared.Snapshot
}

// MARK: - Provider
struct HabitsProvider: TimelineProvider {
    func placeholder(in context: Context) -> HabitsEntry {
        HabitsEntry(date: Date(), snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (HabitsEntry) -> Void) {
        completion(HabitsEntry(date: Date(), snapshot: WidgetShared.loadSnapshot()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<HabitsEntry>) -> Void) {
        let entry = HabitsEntry(date: Date(), snapshot: WidgetShared.loadSnapshot())
        // 15分毎に更新 (アプリ側でも即時更新される)
        let next = Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

// MARK: - Widget
struct HabitsProgressWidget: Widget {
    let kind: String = "HabitsProgressWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HabitsProvider()) { entry in
            HabitsWidgetEntryView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(colors: [
                        Color(red: 69/255, green: 183/255, blue: 209/255),
                        Color(red: 0.2, green: 0.6, blue: 0.8)
                    ], startPoint: .topLeading, endPoint: .bottomTrailing)
                }
        }
        .configurationDisplayName("今日の習慣")
        .description("今日の習慣の達成状況を確認できます。")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Entry View
struct HabitsWidgetEntryView: View {
    var entry: HabitsEntry
    @Environment(\.widgetFamily) var family

    private var rate: Double {
        let s = entry.snapshot
        return s.totalToday > 0 ? Double(s.completedToday) / Double(s.totalToday) : 0
    }

    var body: some View {
        switch family {
        case .systemSmall: smallView
        case .systemLarge: largeView
        default: mediumView
        }
    }

    // MARK: Small
    private var smallView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "checkmark.circle.fill").foregroundColor(.white)
                Text("習慣").font(.system(size: 12, weight: .bold)).foregroundColor(.white)
                Spacer()
            }
            Spacer()
            Text("\(entry.snapshot.completedToday)/\(entry.snapshot.totalToday)")
                .font(.system(size: 28, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
            ProgressView(value: rate).tint(.white)
            HStack(spacing: 4) {
                Image(systemName: "flame.fill")
                Text("\(entry.snapshot.maxStreak)日")
            }
            .font(.caption2.bold())
            .foregroundColor(.white.opacity(0.9))
        }
    }

    // MARK: Medium
    private var mediumView: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("今日の習慣")
                    .font(.caption.bold()).foregroundColor(.white.opacity(0.85))
                Text("\(entry.snapshot.completedToday)/\(entry.snapshot.totalToday)")
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                Text("\(Int(rate * 100))% 達成")
                    .font(.caption2.bold())
                    .foregroundColor(.white.opacity(0.9))
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                    Text("最高\(entry.snapshot.maxStreak)日継続中")
                }
                .font(.caption2)
                .foregroundColor(.white.opacity(0.9))
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .leading, spacing: 4) {
                ForEach(entry.snapshot.items.prefix(4)) { item in
                    HStack(spacing: 6) {
                        Image(systemName: item.completed ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(item.completed ? .green : .white.opacity(0.6))
                        Text(item.emoji).font(.system(size: 13))
                        Text(item.name)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                    }
                }
                if entry.snapshot.items.isEmpty {
                    Text("今日の習慣はありません")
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
                    Text("今日の習慣")
                        .font(.caption.bold()).foregroundColor(.white.opacity(0.85))
                    Text("\(entry.snapshot.completedToday)/\(entry.snapshot.totalToday)")
                        .font(.system(size: 36, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(Int(rate * 100))%")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                        Text("\(entry.snapshot.maxStreak)日")
                    }
                    .font(.caption.bold())
                    .foregroundColor(.white.opacity(0.9))
                }
            }
            ProgressView(value: rate).tint(.white)

            VStack(alignment: .leading, spacing: 6) {
                ForEach(entry.snapshot.items.prefix(6)) { item in
                    HStack(spacing: 8) {
                        Image(systemName: item.completed ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(item.completed ? .green : .white.opacity(0.55))
                        Text(item.emoji).font(.system(size: 15))
                        Text(item.name)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Spacer()
                        if item.streak > 0 {
                            Text("🔥\(item.streak)")
                                .font(.caption2.bold())
                                .foregroundColor(.white.opacity(0.9))
                        }
                    }
                }
                if entry.snapshot.items.isEmpty {
                    Text("今日の習慣はありません。アプリで追加しましょう。")
                        .font(.caption).foregroundColor(.white.opacity(0.85))
                }
            }
        }
    }
}
