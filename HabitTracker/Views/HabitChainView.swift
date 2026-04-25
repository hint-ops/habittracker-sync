import SwiftUI
import SwiftData

struct HabitChainView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: [SortDescriptor(\Habit.sortOrder, order: .forward)]) private var habits: [Habit]
    @State private var selectedHabit: Habit? = nil

    init() {}

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(habits) { h in
                        Button { selectedHabit = h } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle().fill(h.isCompletedToday() ? Color.accentColor : Color.accentColor.opacity(0.2)).frame(width: 28, height: 28)
                                    Text(h.emoji).font(.system(size: 14))
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(h.name).font(.system(size: 14, weight: .semibold))
                                    Text(h.scheduleShortLabel).font(.system(size: 11)).foregroundColor(.secondary)
                                }
                                Spacer()
                                if h.isCompletedToday() { Image(systemName: "checkmark.circle.fill").foregroundColor(.green).font(.system(size: 16)) }
                            }
                            .padding(.vertical, 8).padding(.horizontal, 10)
                            .background(RoundedRectangle(cornerRadius: 10).fill(Color(.tertiarySystemGroupedBackground)))
                        }.buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .navigationTitle("習慣ツリー").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("閉じる") { dismiss() } } }
            .sheet(item: $selectedHabit) { HabitChainDetailSheet(habit: $0) }
        }
    }
}

struct HabitChainDetailSheet: View {
    let habit: Habit
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    ZStack {
                        Circle().fill(Color.accentColor.opacity(0.15)).frame(width: 80, height: 80)
                        Text(habit.emoji).font(.system(size: 40))
                    }
                    Text(habit.name).font(.system(size: 22, weight: .bold, design: .rounded))
                    Text(habit.scheduleShortLabel).font(.system(size: 15)).foregroundColor(.secondary)
                }
                .padding(20)
            }
            .navigationTitle("習慣詳細").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("閉じる") { dismiss() } } }
        }
    }
}
