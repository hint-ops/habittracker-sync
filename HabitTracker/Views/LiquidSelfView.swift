import SwiftUI
import SwiftData

struct LiquidSelfView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \LiquidSelfContext.sortOrder) private var contexts: [LiquidSelfContext]
    @Query(sort: \LiquidSelfEntry.date, order: .reverse) private var entries: [LiquidSelfEntry]
    @Query(sort: \LiquidSelfCoreValue.priority, order: .reverse) private var coreValues: [LiquidSelfCoreValue]

    @State private var showCheckIn = false
    @State private var showCoreValues = false
    @State private var selectedContext: LiquidSelfContext? = nil

    private var todayEntries: [LiquidSelfEntry] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        return entries.filter { cal.isDate($0.date, inSameDayAs: today) }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    headerCard
                    todayCheckInSection
                    contextsSection
                    recentEntriesSection
                }
                .padding(.bottom, 30)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("リキッド自己")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button { showCoreValues = true } label: {
                        Image(systemName: "heart.text.square.fill")
                    }
                }
            }
            .sheet(isPresented: $showCoreValues) {
                LiquidSelfCoreValuesSheet()
            }
            .sheet(item: $selectedContext) { ctx in
                LiquidSelfCheckInSheet(context: ctx)
            }
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "water.waves")
                    .font(.title2)
                    .foregroundStyle(.teal)
                Text("芯は固体、表現は液体")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.secondary)
                Spacer()
            }
            Text("文脈に応じて最適な自分を提示する。弱み・強み・一貫性・柔軟性を使い分ける。")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .lineLimit(3)
            HStack(spacing: 12) {
                Label("\(todayEntries.count)", systemImage: "checkmark.circle.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.green)
                Text("今日のチェックイン")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                Spacer()
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color(.secondarySystemGroupedBackground)))
        .padding(.horizontal, 16)
    }

    private var todayCheckInSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("今日のチェックイン")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 20)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(contexts) { ctx in
                        let done = todayEntries.contains { $0.contextID == ctx.id }
                        Button {
                            selectedContext = ctx
                        } label: {
                            VStack(spacing: 6) {
                                Text(ctx.emoji).font(.system(size: 28))
                                Text(ctx.name)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(done ? .green : .primary)
                                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 14))
                                    .foregroundStyle(done ? .green : .secondary)
                            }
                            .frame(width: 90, height: 90)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(.secondarySystemGroupedBackground))
                                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(ctx.color.opacity(0.4), lineWidth: done ? 2 : 1))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private var contextsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("文脈と目標バランス")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.secondary)
                Spacer()
                NavigationLink("編集") { LiquidSelfContextsEditor() }
                    .font(.system(size: 13, weight: .medium))
            }
            .padding(.horizontal, 20)
            VStack(spacing: 8) {
                ForEach(contexts) { ctx in
                    NavigationLink { LiquidSelfContextDetail(context: ctx) } label: {
                        contextRow(ctx)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func contextRow(_ ctx: LiquidSelfContext) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Text(ctx.emoji).font(.system(size: 22))
                Text(ctx.name).font(.system(size: 15, weight: .semibold))
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 12)).foregroundStyle(.tertiary)
            }
            HStack(spacing: 6) {
                ForEach(LiquidBranch.allCases) { branch in
                    let val = ctx.target(for: branch)
                    HStack(spacing: 2) {
                        Image(systemName: branch.icon).font(.system(size: 8)).foregroundStyle(branch.color)
                        Text("\(val)").font(.system(size: 11, weight: .medium))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
                    .background(branch.color.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                }
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemGroupedBackground)))
    }

    private var recentEntriesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("最近の記録")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 20)
            if entries.isEmpty {
                Text("まだ記録がありません").foregroundStyle(.secondary).padding(.horizontal, 20)
            } else {
                VStack(spacing: 8) {
                    ForEach(entries.prefix(7)) { entry in
                        entryRow(entry)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private func entryRow(_ entry: LiquidSelfEntry) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(entry.contextNameSnapshot).font(.system(size: 14, weight: .semibold))
                Spacer()
                Text(entry.date, style: .date).font(.system(size: 11)).foregroundStyle(.secondary)
                Text(entry.moodEmoji)
            }
            HStack(spacing: 6) {
                ForEach(LiquidBranch.allCases) { branch in
                    let val = entry.actual(for: branch)
                    HStack(spacing: 2) {
                        Image(systemName: branch.icon).font(.system(size: 8)).foregroundStyle(branch.color)
                        Text("\(val)").font(.system(size: 10))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 3)
                    .background(branch.color.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                }
            }
            if !entry.reflection.isEmpty {
                Text(entry.reflection).font(.system(size: 12)).foregroundStyle(.secondary).lineLimit(2)
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemGroupedBackground)))
    }
}
