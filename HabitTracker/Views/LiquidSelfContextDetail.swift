import SwiftUI
import SwiftData

struct LiquidSelfContextDetail: View {
    let context: LiquidSelfContext
    @Query(sort: \LiquidSelfEntry.date, order: .reverse) private var allEntries: [LiquidSelfEntry]

    private var entries: [LiquidSelfEntry] {
        allEntries.filter { $0.contextID == context.id }
    }

    private var avgActual: [LiquidBranch: Double] {
        guard !entries.isEmpty else { return [:] }
        var sums: [LiquidBranch: Double] = [:]
        for e in entries {
            sums[.vulnerability, default: 0] += Double(e.actualVulnerability)
            sums[.strength, default: 0] += Double(e.actualStrength)
            sums[.consistency, default: 0] += Double(e.actualConsistency)
            sums[.flexibility, default: 0] += Double(e.actualFlexibility)
        }
        return sums.mapValues { $0 / Double(entries.count) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                HStack(spacing: 12) {
                    Text(context.emoji).font(.system(size: 48))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(context.name).font(.title2.bold())
                        Text(context.intentionNote).font(.subheadline).foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)

                VStack(spacing: 12) {
                    Text("目標 vs 実績平均")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    ForEach(LiquidBranch.allCases) { branch in
                        let target = context.target(for: branch)
                        let avg = avgActual[branch] ?? 0
                        HStack(spacing: 10) {
                            Image(systemName: branch.icon).foregroundStyle(branch.color)
                            Text(branch.displayName).font(.system(size: 13)).frame(width: 50, alignment: .leading)
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(branch.color.opacity(0.15))
                                        .frame(height: 8)
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(branch.color)
                                        .frame(width: geo.size.width * CGFloat(avg) / 10, height: 8)
                                }
                            }
                            .frame(height: 8)
                            Text("目標 \(target) / 平均 \(String(format: "%.1f", avg))")
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                                .frame(width: 100, alignment: .trailing)
                        }
                    }
                }
                .padding(16)
                .background(RoundedRectangle(cornerRadius: 18).fill(Color(.secondarySystemGroupedBackground)))
                .padding(.horizontal, 16)

                VStack(alignment: .leading, spacing: 10) {
                    Text("記録 \(entries.count)件")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.secondary)
                    if entries.isEmpty {
                        Text("まだ記録がありません").foregroundStyle(.secondary)
                    } else {
                        ForEach(entries.prefix(10)) { e in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(e.date, style: .date).font(.system(size: 12)).foregroundStyle(.secondary)
                                    Text(e.moodEmoji)
                                    Spacer()
                                }
                                if !e.reflection.isEmpty {
                                    Text(e.reflection).font(.system(size: 13)).foregroundStyle(.secondary).lineLimit(2)
                                }
                            }
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 10).fill(Color(.tertiarySystemGroupedBackground)))
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.vertical, 20)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(context.name)
        .navigationBarTitleDisplayMode(.large)
    }
}
