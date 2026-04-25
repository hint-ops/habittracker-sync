import SwiftUI

struct KnowledgeTreeView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var mode = 0
    let files: [(String, String, Color, [String])] = [
        ("HST進学プラン", "hst_plan", .purple, ["慶應→東大理一→HST", "MCAT対策", "AMCAS申請", "PhD課程"]),
        ("Harvard vs HST比較", "harvard_hst", .blue, ["学士入学 vs HST", "D1スポーツ", "Final Club", "紳士クラブ"]),
        ("30分8800mロードマップ", "run_roadmap", .pink, ["Phase 0-5", "基礎心肺", "距離延長", "乳酸閾値", "ピーク"]),
        ("ONE PIECE知識体系", "onepiece", .orange, ["悪魔の実", "海賊団", "世界政府", "歴史"]),
        ("サッカー上達ガイド", "soccer", .green, ["基礎技術", "戦術理解", "フィジカル", "メンタル"]),
        ("プレミアリーグ知識", "premier", .indigo, ["クラブ紹介", "戦術", "選手", "歴史"])
    ]
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("表示", selection: $mode) {
                    Text("ツリー").tag(0)
                    Text("カテゴリー").tag(1)
                }
                .pickerStyle(.segmented).padding(.horizontal, 16).padding(.top, 8)
                if mode == 0 { treeBody } else { listBody }
            }
            .navigationTitle("知識ツリー").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("閉じる") { dismiss() } } }
        }
    }
    var treeBody: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(files.indices, id: \.self) { i in
                    let item = files[i]
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            Image(systemName: "doc.text.fill").foregroundColor(item.2)
                            Text(item.0).font(.system(size: 16, weight: .bold))
                            Spacer()
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(item.3.indices, id: \.self) { j in
                                HStack(spacing: 8) {
                                    Circle().fill(item.2).frame(width: 6, height: 6)
                                    Text(item.3[j]).font(.system(size: 13)).foregroundColor(.primary)
                                    Spacer()
                                }
                            }
                        }
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemGroupedBackground)))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(item.2.opacity(0.15), lineWidth: 1))
                }
            }
            .padding(16)
        }
    }
    var listBody: some View {
        List {
            ForEach(files, id: \.0) { item in
                HStack(spacing: 12) {
                    Image(systemName: "doc.text.fill").foregroundColor(item.2)
                    Text(item.0).font(.system(size: 15, weight: .semibold))
                    Spacer()
                    Text("\(item.3.count)項目").font(.system(size: 12)).foregroundColor(.secondary)
                }
                .padding(.vertical, 4)
            }
        }
        .listStyle(.plain)
    }
}
