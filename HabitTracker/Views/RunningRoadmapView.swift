import SwiftUI
import SwiftData

// MARK: - Data Models

struct RoadmapPhase: Identifiable, Hashable {
    let id: String
    let name: String
    let subtitle: String
    let durationWeeks: Int
    let description: String
    let criteria: [String]
    let color: Color
    let weeks: [RoadmapWeek]
    let prerequisiteID: String?
}

struct RoadmapWeek: Identifiable, Hashable {
    let id: Int
    let focus: String
    let days: [RoadmapDay]
}

struct RoadmapDay: Identifiable, Hashable {
    let id: String
    let weekday: String
    let content: String
    let duration: String
    let isKey: Bool
}

// MARK: - Static Data

extension RoadmapPhase {
    static let allPhases: [RoadmapPhase] = [
        RoadmapPhase(
            id: "phase0",
            name: "Phase 0",
            subtitle: "スタート判定",
            durationWeeks: 0,
            description: "基礎チェックと準備",
            criteria: [
                "10分間で1800m以上走れる",
                "心拍計測デバイスを所持",
                "膝・足首・股関節に痛みなし"
            ],
            color: .gray,
            weeks: [],
            prerequisiteID: nil
        ),
        RoadmapPhase(
            id: "phaseA",
            name: "Phase A",
            subtitle: "基礎心肺＋走慣らし",
            durationWeeks: 4,
            description: "30分間ノンストップジョギングを完遂し、ペース感覚を醸成する",
            criteria: [
                "30分間ノンストップで走りきれる",
                "走後10分で心拍が100bpm以下に回復",
                "翌日筋肉痛がないまたは軽微"
            ],
            color: .green,
            weeks: [
                RoadmapWeek(id: 1, focus: "スタート", days: [
                    RoadmapDay(id: "A1-月", weekday: "月", content: "ジョグ", duration: "20分", isKey: true),
                    RoadmapDay(id: "A1-水", weekday: "水", content: "ジョグ", duration: "20分", isKey: true),
                    RoadmapDay(id: "A1-金", weekday: "金", content: "ジョグ", duration: "20分", isKey: true)
                ]),
                RoadmapWeek(id: 2, focus: "慣らし", days: [
                    RoadmapDay(id: "A2-月", weekday: "月", content: "ジョグ", duration: "25分", isKey: true),
                    RoadmapDay(id: "A2-水", weekday: "水", content: "ジョグ", duration: "25分", isKey: true),
                    RoadmapDay(id: "A2-金", weekday: "金", content: "ジョグ", duration: "20分", isKey: true)
                ]),
                RoadmapWeek(id: 3, focus: "慣らし", days: [
                    RoadmapDay(id: "A3-月", weekday: "月", content: "ジョグ", duration: "25分", isKey: true),
                    RoadmapDay(id: "A3-水", weekday: "水", content: "ジョグ", duration: "25分", isKey: true),
                    RoadmapDay(id: "A3-金", weekday: "金", content: "ジョグ", duration: "25分", isKey: true),
                    RoadmapDay(id: "A3-土", weekday: "土", content: "ジョグ", duration: "20分", isKey: false)
                ]),
                RoadmapWeek(id: 4, focus: "定着", days: [
                    RoadmapDay(id: "A4-月", weekday: "月", content: "ジョグ", duration: "30分", isKey: true),
                    RoadmapDay(id: "A4-水", weekday: "水", content: "ジョグ", duration: "30分", isKey: true),
                    RoadmapDay(id: "A4-金", weekday: "金", content: "歩走", duration: "40分", isKey: true),
                    RoadmapDay(id: "A4-土", weekday: "土", content: "軽ジョグ", duration: "20分", isKey: false)
                ])
            ],
            prerequisiteID: "phase0"
        ),
        RoadmapPhase(
            id: "phaseB",
            name: "Phase B",
            subtitle: "距離延長＋ペース強化",
            durationWeeks: 6,
            description: "5kmノンストップ完走とキロ5分ペースの維持を目指す",
            criteria: [
                "5kmを5:30/km以下で完走",
                "3kmを5:10/kmで心拍165以下を維持",
                "30分ジョグで5km以上の距離を確保"
            ],
            color: .mint,
            weeks: [
                RoadmapWeek(id: 5, focus: "5km獲得", days: [
                    RoadmapDay(id: "B5-月", weekday: "月", content: "ジョグ", duration: "20分", isKey: false),
                    RoadmapDay(id: "B5-水", weekday: "水", content: "距離走", duration: "5km", isKey: true),
                    RoadmapDay(id: "B5-金", weekday: "金", content: "ペース走", duration: "2km×2", isKey: true),
                    RoadmapDay(id: "B5-土", weekday: "土", content: "ジョグ", duration: "20分", isKey: false)
                ]),
                RoadmapWeek(id: 6, focus: "5km獲得", days: [
                    RoadmapDay(id: "B6-月", weekday: "月", content: "ジョグ", duration: "20分", isKey: false),
                    RoadmapDay(id: "B6-水", weekday: "水", content: "距離走", duration: "5km", isKey: true),
                    RoadmapDay(id: "B6-金", weekday: "金", content: "ペース走", duration: "2km×2", isKey: true),
                    RoadmapDay(id: "B6-土", weekday: "土", content: "ジョグ", duration: "20分", isKey: false)
                ]),
                RoadmapWeek(id: 7, focus: "ペース定着", days: [
                    RoadmapDay(id: "B7-月", weekday: "月", content: "ジョグ", duration: "30分", isKey: false),
                    RoadmapDay(id: "B7-水", weekday: "水", content: "距離走", duration: "5km", isKey: true),
                    RoadmapDay(id: "B7-金", weekday: "金", content: "インターバル", duration: "400m×4", isKey: true),
                    RoadmapDay(id: "B7-土", weekday: "土", content: "クロス", duration: "20分", isKey: false)
                ]),
                RoadmapWeek(id: 8, focus: "ペース定着", days: [
                    RoadmapDay(id: "B8-月", weekday: "月", content: "ジョグ", duration: "30分", isKey: false),
                    RoadmapDay(id: "B8-水", weekday: "水", content: "距離走", duration: "5km", isKey: true),
                    RoadmapDay(id: "B8-金", weekday: "金", content: "インターバル", duration: "400m×4", isKey: true),
                    RoadmapDay(id: "B8-土", weekday: "土", content: "クロス", duration: "20分", isKey: false)
                ]),
                RoadmapWeek(id: 9, focus: "連続走", days: [
                    RoadmapDay(id: "B9-月", weekday: "月", content: "ジョグ", duration: "30分", isKey: false),
                    RoadmapDay(id: "B9-水", weekday: "水", content: "距離走", duration: "6km", isKey: true),
                    RoadmapDay(id: "B9-金", weekday: "金", content: "テンポ走", duration: "3km", isKey: true),
                    RoadmapDay(id: "B9-土", weekday: "土", content: "ジョグ", duration: "30分", isKey: false)
                ]),
                RoadmapWeek(id: 10, focus: "連続走", days: [
                    RoadmapDay(id: "B10-月", weekday: "月", content: "ジョグ", duration: "30分", isKey: false),
                    RoadmapDay(id: "B10-水", weekday: "水", content: "距離走", duration: "6km", isKey: true),
                    RoadmapDay(id: "B10-金", weekday: "金", content: "テンポ走", duration: "3km", isKey: true),
                    RoadmapDay(id: "B10-土", weekday: "土", content: "ジョグ", duration: "30分", isKey: false)
                ])
            ],
            prerequisiteID: "phaseA"
        ),
        RoadmapPhase(
            id: "phaseC",
            name: "Phase C",
            subtitle: "乳酸閾値＋インターバル",
            durationWeeks: 6,
            description: "LTペースで2km維持と400mインターバル8本を完遂する",
            criteria: [
                "5kmを4:55/kmで完遂（=24分35秒）",
                "800m×4本の平均が3分20秒以内（=4:10/km換算）",
                "走後翌日、下肢に慢性的疲労感がない"
            ],
            color: .blue,
            weeks: [
                RoadmapWeek(id: 11, focus: "LT体感", days: [
                    RoadmapDay(id: "C11-月", weekday: "月", content: "ジョグ", duration: "40分", isKey: false),
                    RoadmapDay(id: "C11-水", weekday: "水", content: "LT走", duration: "2km×2", isKey: true),
                    RoadmapDay(id: "C11-金", weekday: "金", content: "インターバル", duration: "400m×6", isKey: true),
                    RoadmapDay(id: "C11-土", weekday: "土", content: "回復ジョグ", duration: "30分", isKey: false)
                ]),
                RoadmapWeek(id: 12, focus: "LT体感", days: [
                    RoadmapDay(id: "C12-月", weekday: "月", content: "ジョグ", duration: "40分", isKey: false),
                    RoadmapDay(id: "C12-水", weekday: "水", content: "LT走", duration: "2km×2", isKey: true),
                    RoadmapDay(id: "C12-金", weekday: "金", content: "インターバル", duration: "400m×6", isKey: true),
                    RoadmapDay(id: "C12-土", weekday: "土", content: "回復ジョグ", duration: "30分", isKey: false)
                ]),
                RoadmapWeek(id: 13, focus: "LT延長", days: [
                    RoadmapDay(id: "C13-月", weekday: "月", content: "起伏ジョグ", duration: "40分", isKey: false),
                    RoadmapDay(id: "C13-水", weekday: "水", content: "LT走", duration: "3km+1km", isKey: true),
                    RoadmapDay(id: "C13-金", weekday: "金", content: "インターバル", duration: "400m×8", isKey: true),
                    RoadmapDay(id: "C13-土", weekday: "土", content: "ジョグ", duration: "30分", isKey: false)
                ]),
                RoadmapWeek(id: 14, focus: "LT延長", days: [
                    RoadmapDay(id: "C14-月", weekday: "月", content: "起伏ジョグ", duration: "40分", isKey: false),
                    RoadmapDay(id: "C14-水", weekday: "水", content: "LT走", duration: "3km+1km", isKey: true),
                    RoadmapDay(id: "C14-金", weekday: "金", content: "インターバル", duration: "400m×8", isKey: true),
                    RoadmapDay(id: "C14-土", weekday: "土", content: "ジョグ", duration: "30分", isKey: false)
                ]),
                RoadmapWeek(id: 15, focus: "LT連続", days: [
                    RoadmapDay(id: "C15-月", weekday: "月", content: "ジョグ", duration: "45分", isKey: false),
                    RoadmapDay(id: "C15-水", weekday: "水", content: "テンポ走", duration: "5km", isKey: true),
                    RoadmapDay(id: "C15-金", weekday: "金", content: "インターバル", duration: "800m×4", isKey: true),
                    RoadmapDay(id: "C15-土", weekday: "土", content: "回復ジョグ", duration: "30分", isKey: false)
                ]),
                RoadmapWeek(id: 16, focus: "LT連続", days: [
                    RoadmapDay(id: "C16-月", weekday: "月", content: "ジョグ", duration: "45分", isKey: false),
                    RoadmapDay(id: "C16-水", weekday: "水", content: "テンポ走", duration: "5km", isKey: true),
                    RoadmapDay(id: "C16-金", weekday: "金", content: "インターバル", duration: "800m×4", isKey: true),
                    RoadmapDay(id: "C16-土", weekday: "土", content: "回復ジョグ", duration: "30分", isKey: false)
                ])
            ],
            prerequisiteID: "phaseB"
        ),
        RoadmapPhase(
            id: "phaseD",
            name: "Phase D",
            subtitle: "10km獲得＋ペース転換",
            durationWeeks: 6,
            description: "10kmノンストップ完走とキロ4:30ペース3km維持を目指す",
            criteria: [
                "10kmを50分以内（5:00/km）で完走",
                "1kmインターバル4本の平均が4分15秒以内",
                "ジョグ40分で心拍140bpm以下を維持"
            ],
            color: .indigo,
            weeks: [
                RoadmapWeek(id: 17, focus: "10km獲得", days: [
                    RoadmapDay(id: "D17-月", weekday: "月", content: "ジョグ", duration: "40分", isKey: false),
                    RoadmapDay(id: "D17-水", weekday: "水", content: "距離走", duration: "8km", isKey: true),
                    RoadmapDay(id: "D17-金", weekday: "金", content: "ペース走", duration: "5km", isKey: true),
                    RoadmapDay(id: "D17-土", weekday: "土", content: "ジョグ", duration: "30分", isKey: false)
                ]),
                RoadmapWeek(id: 18, focus: "10km獲得", days: [
                    RoadmapDay(id: "D18-月", weekday: "月", content: "ジョグ", duration: "40分", isKey: false),
                    RoadmapDay(id: "D18-水", weekday: "水", content: "距離走", duration: "8km", isKey: true),
                    RoadmapDay(id: "D18-金", weekday: "金", content: "ペース走", duration: "5km", isKey: true),
                    RoadmapDay(id: "D18-土", weekday: "土", content: "ジョグ", duration: "30分", isKey: false)
                ]),
                RoadmapWeek(id: 19, focus: "10km定着", days: [
                    RoadmapDay(id: "D19-月", weekday: "月", content: "ジョグ", duration: "45分", isKey: false),
                    RoadmapDay(id: "D19-水", weekday: "水", content: "距離走", duration: "10km", isKey: true),
                    RoadmapDay(id: "D19-金", weekday: "金", content: "テンポ走", duration: "6km", isKey: true),
                    RoadmapDay(id: "D19-土", weekday: "土", content: "ジョグ", duration: "30分", isKey: false)
                ]),
                RoadmapWeek(id: 20, focus: "10km定着", days: [
                    RoadmapDay(id: "D20-月", weekday: "月", content: "ジョグ", duration: "45分", isKey: false),
                    RoadmapDay(id: "D20-水", weekday: "水", content: "距離走", duration: "10km", isKey: true),
                    RoadmapDay(id: "D20-金", weekday: "金", content: "テンポ走", duration: "6km", isKey: true),
                    RoadmapDay(id: "D20-土", weekday: "土", content: "ジョグ", duration: "30分", isKey: false)
                ]),
                RoadmapWeek(id: 21, focus: "目標近接", days: [
                    RoadmapDay(id: "D21-月", weekday: "月", content: "軽ジョグ", duration: "30分", isKey: false),
                    RoadmapDay(id: "D21-水", weekday: "水", content: "距離走", duration: "10km", isKey: true),
                    RoadmapDay(id: "D21-金", weekday: "金", content: "インターバル", duration: "1km×4", isKey: true),
                    RoadmapDay(id: "D21-土", weekday: "土", content: "回復", duration: "休足", isKey: false)
                ]),
                RoadmapWeek(id: 22, focus: "目標近接", days: [
                    RoadmapDay(id: "D22-月", weekday: "月", content: "軽ジョグ", duration: "30分", isKey: false),
                    RoadmapDay(id: "D22-水", weekday: "水", content: "距離走", duration: "10km", isKey: true),
                    RoadmapDay(id: "D22-金", weekday: "金", content: "インターバル", duration: "1km×4", isKey: true),
                    RoadmapDay(id: "D22-土", weekday: "土", content: "回復", duration: "休足", isKey: false)
                ])
            ],
            prerequisiteID: "phaseC"
        ),
        RoadmapPhase(
            id: "phaseE",
            name: "Phase E",
            subtitle: "30分8800m特化＋ピーク",
            durationWeeks: 6,
            description: "30分間走で8400m→8800m達成を目指す最終フェーズ",
            criteria: [
                "30分間走で8400m達成（=4:17/km）",
                "30分間走で8800m達成（=4:08/km）",
                "ラスト5分でスパート可能"
            ],
            color: .pink,
            weeks: [
                RoadmapWeek(id: 23, focus: "ペース体感", days: [
                    RoadmapDay(id: "E23-月", weekday: "月", content: "軽ジョグ", duration: "40分", isKey: false),
                    RoadmapDay(id: "E23-水", weekday: "水", content: "距離走", duration: "6km", isKey: true),
                    RoadmapDay(id: "E23-金", weekday: "金", content: "インターバル", duration: "400m×10", isKey: true),
                    RoadmapDay(id: "E23-土", weekday: "土", content: "ジョグ", duration: "30分", isKey: false)
                ]),
                RoadmapWeek(id: 24, focus: "ペース体感", days: [
                    RoadmapDay(id: "E24-月", weekday: "月", content: "軽ジョグ", duration: "40分", isKey: false),
                    RoadmapDay(id: "E24-水", weekday: "水", content: "距離走", duration: "6km", isKey: true),
                    RoadmapDay(id: "E24-金", weekday: "金", content: "インターバル", duration: "400m×10", isKey: true),
                    RoadmapDay(id: "E24-土", weekday: "土", content: "ジョグ", duration: "30分", isKey: false)
                ]),
                RoadmapWeek(id: 25, focus: "30分特化", days: [
                    RoadmapDay(id: "E25-月", weekday: "月", content: "ジョグ", duration: "40分", isKey: false),
                    RoadmapDay(id: "E25-水", weekday: "水", content: "30分テスト", duration: "全力", isKey: true),
                    RoadmapDay(id: "E25-金", weekday: "金", content: "インターバル", duration: "200m×12", isKey: true),
                    RoadmapDay(id: "E25-土", weekday: "土", content: "回復", duration: "30分", isKey: false)
                ]),
                RoadmapWeek(id: 26, focus: "30分特化", days: [
                    RoadmapDay(id: "E26-月", weekday: "月", content: "ジョグ", duration: "40分", isKey: false),
                    RoadmapDay(id: "E26-水", weekday: "水", content: "30分テスト", duration: "全力", isKey: true),
                    RoadmapDay(id: "E26-金", weekday: "金", content: "インターバル", duration: "200m×12", isKey: true),
                    RoadmapDay(id: "E26-土", weekday: "土", content: "回復", duration: "30分", isKey: false)
                ]),
                RoadmapWeek(id: 27, focus: "ピーク", days: [
                    RoadmapDay(id: "E27-月", weekday: "月", content: "超軽ジョグ", duration: "30分", isKey: false),
                    RoadmapDay(id: "E27-水", weekday: "水", content: "30分テスト", duration: "8800m", isKey: true),
                    RoadmapDay(id: "E27-金", weekday: "金", content: "インターバル", duration: "400m×6", isKey: true),
                    RoadmapDay(id: "E27-土", weekday: "土", content: "回復", duration: "休足", isKey: false)
                ]),
                RoadmapWeek(id: 28, focus: "ピーク", days: [
                    RoadmapDay(id: "E28-月", weekday: "月", content: "超軽ジョグ", duration: "30分", isKey: false),
                    RoadmapDay(id: "E28-水", weekday: "水", content: "30分テスト", duration: "8800m", isKey: true),
                    RoadmapDay(id: "E28-金", weekday: "金", content: "インターバル", duration: "400m×6", isKey: true),
                    RoadmapDay(id: "E28-土", weekday: "土", content: "回復", duration: "休足", isKey: false)
                ])
            ],
            prerequisiteID: "phaseD"
        )
    ]
}

// MARK: - Main View

struct RunningRoadmapView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: [SortDescriptor(\RunSession.startDate, order: .reverse)])
    private var allRuns: [RunSession]
    @Query var configs: [RoadmapPhaseConfig]
    @Query var allHabits: [Habit]

    @State private var selectedPhaseID: String? = nil
    @State private var manualChecks: [String: Bool] = [:]
    @State private var editingConfig: RoadmapPhaseConfig? = nil
    @State private var showPhaseEditor = false
    @State private var showSimpleStretch = false
    @State private var toastMessage: String? = nil

    private let udKey = "runningRoadmapManualChecks_v1"

    // MARK: - Computed Records

    private var best30minDistance: Double {
        allRuns
            .filter { $0.duration >= 1700 && $0.duration <= 2100 }
            .max(by: { $0.totalDistance < $1.totalDistance })?
            .totalDistance ?? 0
    }

    private var best5kPaceSecPerKm: Double {
        let runs5k = allRuns.filter { $0.totalDistance >= 4800 && $0.totalDistance <= 5500 }
        guard !runs5k.isEmpty else { return 0 }
        return runs5k.map { $0.duration / ($0.totalDistance / 1000.0) }.min() ?? 0
    }

    private var best10kTimeSec: Double {
        let runs10k = allRuns.filter { $0.totalDistance >= 9500 && $0.totalDistance <= 10500 }
        guard !runs10k.isEmpty else { return 0 }
        return runs10k.map { $0.duration }.min() ?? 0
    }

    private var best30minPaceSecPerKm: Double {
        guard best30minDistance > 0 else { return 0 }
        return 1800.0 / (best30minDistance / 1000.0)
    }

    // MARK: - Phase Auto Status

    private func autoCompleted(_ phase: RoadmapPhase) -> Bool {
        switch phase.id {
        case "phase0":
            return !allRuns.isEmpty
        case "phaseA":
            return allRuns.contains { $0.duration >= 1700 && $0.duration <= 2100 && $0.totalDistance >= 3500 }
        case "phaseB":
            return best5kPaceSecPerKm > 0 && best5kPaceSecPerKm <= 330 // 5:30/km = 330s
        case "phaseC":
            return best5kPaceSecPerKm > 0 && best5kPaceSecPerKm <= 295 // 4:55/km = 295s
        case "phaseD":
            return best10kTimeSec > 0 && best10kTimeSec <= 3000 // 50min = 3000s
        case "phaseE":
            return best30minDistance >= 8800
        default:
            return false
        }
    }

    private func isCompleted(_ phase: RoadmapPhase) -> Bool {
        autoCompleted(phase) || (manualChecks[phase.id] ?? false)
    }

    private func isUnlocked(_ phase: RoadmapPhase) -> Bool {
        guard let prereq = phase.prerequisiteID else { return true }
        guard let prereqPhase = RoadmapPhase.allPhases.first(where: { $0.id == prereq }) else { return true }
        return isCompleted(prereqPhase)
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    phaseTreeSection
                    if let selectedID = selectedPhaseID,
                       let phase = RoadmapPhase.allPhases.first(where: { $0.id == selectedID }),
                       let config = configs.first(where: { $0.phaseID == selectedID }) {
                        phaseCalendarSection(phase, config: config)
                    }
                    recordsSection
                    tipsSection
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("30分8800m ロードマップ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .onAppear {
                loadManualChecks()
                ensureConfigs()
            }
            .sheet(item: $editingConfig) { config in
                RoadmapPhaseEditorSheet(config: config, allPhases: RoadmapPhase.allPhases, configs: configs)
            }
            .sheet(isPresented: $showSimpleStretch) {
                SimpleStretchSetView()
            }
            .overlay {
                if let msg = toastMessage {
                    VStack {
                        Spacer()
                        Text(msg)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(Color.black.opacity(0.75))
                            .cornerRadius(12)
                            .padding(.bottom, 20)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    .animation(.easeInOut(duration: 0.3), value: toastMessage != nil)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            toastMessage = nil
                        }
                    }
                }
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.pink, .orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                    .shadow(color: .pink.opacity(0.3), radius: 16, x: 0, y: 8)

                Image(systemName: "flag.checkered.circle.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.white)
            }

            VStack(spacing: 4) {
                Text("30分8800m 達成ロードマップ")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                Text("Phase 0 → E  想定6〜7ヶ月")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }

            HStack(spacing: 12) {
                recordPill(
                    value: best30minDistance > 0 ? String(format: "%.0f", best30minDistance) : "--",
                    unit: "m",
                    label: "30分ベスト",
                    color: .pink
                )
                recordPill(
                    value: best5kPaceSecPerKm > 0 ? paceString(best5kPaceSecPerKm) : "--",
                    unit: "/km",
                    label: "5kmベスト",
                    color: .blue
                )
                recordPill(
                    value: best10kTimeSec > 0 ? timeString(best10kTimeSec) : "--",
                    unit: "",
                    label: "10kmベスト",
                    color: .indigo
                )
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.pink.opacity(0.2), lineWidth: 1)
                )
        )
    }

    private func recordPill(value: String, unit: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                Text(unit)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }

    // MARK: - Phase Tree

    private var phaseTreeSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Label("スキルツリー", systemImage: "arrow.triangle.branch")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.secondary)
                .padding(.bottom, 12)

            VStack(spacing: 0) {
                ForEach(Array(RoadmapPhase.allPhases.enumerated()), id: \.offset) { index, phase in
                    let config = configs.first(where: { $0.phaseID == phase.id })
                    phaseNode(phase, config: config, isFirst: index == 0, isLast: index == RoadmapPhase.allPhases.count - 1)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.secondarySystemGroupedBackground))
            )
        }
    }

    private func phaseNode(_ phase: RoadmapPhase, config: RoadmapPhaseConfig?, isFirst: Bool, isLast: Bool) -> some View {
        let unlocked = isUnlocked(phase)
        let completed = isCompleted(phase)
        let selected = selectedPhaseID == phase.id
        let rate = habitCompletionRate(for: phase.id)
        let hasHabit = rate >= 0

        return VStack(spacing: 0) {
            HStack(spacing: 14) {
                // Connector + Circle
                ZStack {
                    if !isFirst {
                        Rectangle()
                            .fill(completed ? phase.color : Color.gray.opacity(0.3))
                            .frame(width: 3)
                            .offset(y: -28)
                            .frame(height: 56)
                    }

                    Circle()
                        .fill(completed ? phase.color : (unlocked ? phase.color.opacity(0.3) : Color.gray.opacity(0.2)))
                        .frame(width: 36, height: 36)
                        .overlay(
                            Group {
                                if completed {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.white)
                                } else if unlocked {
                                    Text(String(phase.id.last ?? "?"))
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(phase.color)
                                } else {
                                    Image(systemName: "lock.fill")
                                        .font(.system(size: 12))
                                        .foregroundColor(.gray)
                                }
                            }
                        )
                }
                .frame(width: 36)

                // Content
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(phase.name)
                            .font(.system(size: 16, weight: .bold))
                        Text(phase.subtitle)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                        Spacer()
                        if unlocked && !completed {
                            Toggle("", isOn: Binding(
                                get: { manualChecks[phase.id] ?? false },
                                set: { newValue in
                                    manualChecks[phase.id] = newValue
                                    saveManualChecks()
                                }
                            ))
                            .toggleStyle(.checkmark)
                            .labelsHidden()
                        }
                    }

                    let effectiveWeeks = config?.weeks ?? phase.durationWeeks
                    Text("\(effectiveWeeks)週間 ・ \(phase.description)")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .lineLimit(2)

                    HStack(spacing: 8) {
                        if completed {
                            Label("達成済み", systemImage: "checkmark.seal.fill")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(.green)
                        } else if !unlocked {
                            Label("前提フェーズを達成してください", systemImage: "lock")
                                .font(.system(size: 11))
                                .foregroundColor(.gray)
                        }
                        if hasHabit {
                            let pct = Int(rate * 100)
                            Label("\(pct)% 完了", systemImage: "flame.fill")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(.orange)
                        }
                    }
                }
                .opacity(unlocked ? 1.0 : 0.5)

                Spacer()

                if let cfg = config, unlocked {
                    Button {
                        editingConfig = cfg
                    } label: {
                        Image(systemName: "pencil.circle")
                            .font(.system(size: 18))
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                    Button {
                        syncPhaseToHabit(phase, config: cfg)
                    } label: {
                        Image(systemName: hasHabit ? "checkmark.circle.badge.checkmark" : "bolt.badge.clock")
                            .font(.system(size: 18))
                            .foregroundColor(hasHabit ? .orange : .secondary)
                    }
                    .buttonStyle(.plain)
                }

                Image(systemName: selected ? "chevron.up" : "chevron.down")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
            .onTapGesture {
                guard unlocked else { return }
                withAnimation(.easeInOut(duration: 0.25)) {
                    if selectedPhaseID == phase.id {
                        selectedPhaseID = nil
                    } else {
                        selectedPhaseID = phase.id
                    }
                }
            }

            if !isLast {
                Divider()
                    .padding(.leading, 50)
            }
        }
    }

    // MARK: - Phase Calendar

    private func phaseCalendarSection(_ phase: RoadmapPhase, config: RoadmapPhaseConfig) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("\(phase.name) カレンダー", systemImage: "calendar")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(config.weeks)週間")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            if phase.criteria.isEmpty == false {
                VStack(alignment: .leading, spacing: 6) {
                    Text("クリア判定")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.secondary)
                    ForEach(phase.criteria, id: \.self) { criterion in
                        HStack(alignment: .top, spacing: 6) {
                            let autoMet = autoCriterionMet(criterion)
                            let manual = manualChecks[phase.id] ?? false
                            Image(systemName: (autoMet || manual) ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 12))
                                .foregroundColor((autoMet || manual) ? .green : .gray)
                            Text(criterion)
                                .font(.system(size: 12))
                                .foregroundColor(.primary)
                        }
                    }
                }
                .padding(12)
                .background(Color(.tertiarySystemGroupedBackground))
                .cornerRadius(12)
            }

            // Show only as many weeks as configured, cycling week patterns if shorter
            let displayWeeks = min(phase.weeks.count, config.weeks)
            ForEach(Array(phase.weeks.prefix(displayWeeks))) { week in
                weekCard(week, phaseColor: phase.color)
            }
            if config.weeks > phase.weeks.count {
                let remaining = config.weeks - phase.weeks.count
                let lastPattern = phase.weeks.last
                ForEach(0..<remaining, id: \.self) { offset in
                    if let base = lastPattern {
                        let extendedWeek = RoadmapWeek(
                            id: base.id + offset + 1,
                            focus: "\(base.focus)（延長）",
                            days: base.days
                        )
                        weekCard(extendedWeek, phaseColor: phase.color)
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(phase.color.opacity(0.25), lineWidth: 1)
                )
        )
    }

    private func weekCard(_ week: RoadmapWeek, phaseColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Week \(week.id)")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(phaseColor)
                Text(week.focus)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                Spacer()
            }

            VStack(spacing: 6) {
                ForEach(week.days) { day in
                    HStack(spacing: 10) {
                        Text(day.weekday)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(day.isKey ? phaseColor : .secondary)
                            .frame(width: 24, alignment: .leading)

                        Text(day.content)
                            .font(.system(size: 13))
                            .foregroundColor(.primary)

                        Spacer()

                        Text(day.duration)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(
                                Capsule()
                                    .fill(day.isKey ? phaseColor.opacity(0.12) : Color(.tertiarySystemGroupedBackground))
                            )
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(day.isKey ? phaseColor.opacity(0.06) : Color.clear)
                    )
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.tertiarySystemGroupedBackground))
        )
    }

    // MARK: - Records Section

    private var recordsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("数値目標早見表", systemImage: "chart.bar.xaxis")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.secondary)

            VStack(spacing: 0) {
                milestoneRow("スタートライン", "10分走1800m", "7:00/km", best30minDistance > 0)
                Divider()
                milestoneRow("ジョグ定着", "30分走4km", "7:30/km", best30minDistance >= 4000)
                Divider()
                milestoneRow("5km獲得", "5km走", "5:30/km", best5kPaceSecPerKm > 0 && best5kPaceSecPerKm <= 330)
                Divider()
                milestoneRow("LTペース体感", "5km走", "4:55/km", best5kPaceSecPerKm > 0 && best5kPaceSecPerKm <= 295)
                Divider()
                milestoneRow("10km獲得", "10km走", "5:00/km", best10kTimeSec > 0 && best10kTimeSec <= 3000)
                Divider()
                milestoneRow("目標達成", "30分8800m", "4:08/km", best30minDistance >= 8800)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.tertiarySystemGroupedBackground))
            )
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    private func milestoneRow(_ title: String, _ distance: String, _ pace: String, _ achieved: Bool) -> some View {
        HStack {
            HStack(spacing: 6) {
                Image(systemName: achieved ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 14))
                    .foregroundColor(achieved ? .green : .gray.opacity(0.5))
                Text(title)
                    .font(.system(size: 14, weight: .medium))
            }
            Spacer()
            Text(distance)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
            Text(pace)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(achieved ? .green : .secondary)
                .frame(width: 60, alignment: .trailing)
        }
        .padding(.vertical, 8)
    }

    // MARK: - Tips

    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("並行スキル", systemImage: "figure.stand")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.secondary)
                Spacer()
                Button {
                    showSimpleStretch = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "play.circle.fill")
                        Text("簡単柔軟")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.mint)
                    .cornerRadius(8)
                }
                .buttonStyle(.plain)
            }

            VStack(alignment: .leading, spacing: 8) {
                tipRow("股関節ストレッチ", "毎日", "必須")
                tipRow("体幹（コア）", "週2回", "必須")
                tipRow("脛骨前筋・ふくらはぎ", "週2回", "必須")
                tipRow("睡眠7時間", "毎日", "必須")
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    private func tipRow(_ title: String, _ freq: String, _ priority: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 13))
            Spacer()
            Text(freq)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(priority)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Color.orange)
                .cornerRadius(6)
        }
    }

    // MARK: - Helpers

    private func paceString(_ secPerKm: Double) -> String {
        let m = Int(secPerKm) / 60
        let s = Int(secPerKm) % 60
        return String(format: "%d'%02d\"", m, s)
    }

    private func timeString(_ seconds: Double) -> String {
        let m = Int(seconds) / 60
        let s = Int(seconds) % 60
        return String(format: "%d:%02d", m, s)
    }

    private func autoCriterionMet(_ criterion: String) -> Bool {
        if criterion.contains("10分") && criterion.contains("1800") {
            return allRuns.contains { $0.duration >= 540 && $0.duration <= 720 && $0.totalDistance >= 1500 }
        }
        if criterion.contains("30分") && criterion.contains("走りきれる") {
            return allRuns.contains { $0.duration >= 1700 && $0.duration <= 2100 }
        }
        if criterion.contains("5:30") {
            return best5kPaceSecPerKm > 0 && best5kPaceSecPerKm <= 330
        }
        if criterion.contains("5:10") {
            return best5kPaceSecPerKm > 0 && best5kPaceSecPerKm <= 310
        }
        if criterion.contains("4:55") {
            return best5kPaceSecPerKm > 0 && best5kPaceSecPerKm <= 295
        }
        if criterion.contains("3分20秒") {
            return false // interval detection not available from RunSession
        }
        if criterion.contains("50分") {
            return best10kTimeSec > 0 && best10kTimeSec <= 3000
        }
        if criterion.contains("8400") {
            return best30minDistance >= 8400
        }
        if criterion.contains("8800") {
            return best30minDistance >= 8800
        }
        if criterion.contains("心拍") || criterion.contains("筋肉痛") {
            return false // not auto-detectable
        }
        return false
    }

    private func loadManualChecks() {
        if let data = UserDefaults.standard.data(forKey: udKey),
           let dict = try? JSONDecoder().decode([String: Bool].self, from: data) {
            manualChecks = dict
        }
    }

    private func saveManualChecks() {
        if let data = try? JSONEncoder().encode(manualChecks) {
            UserDefaults.standard.set(data, forKey: udKey)
        }
    }

    // MARK: - Config & Habit Sync

    private func ensureConfigs() {
        guard configs.isEmpty else { return }
        let defaults = RoadmapPhaseConfig.defaultConfigs()
        for cfg in defaults {
            modelContext.insert(cfg)
        }
        try? modelContext.save()
    }

    private func syncPhaseToHabit(_ phase: RoadmapPhase, config: RoadmapPhaseConfig) {
        // Remove old habit if exists and ID mismatch
        if let linkedID = config.linkedHabitID,
           let existing = allHabits.first(where: { $0.id.uuidString == linkedID }) {
            // update specificDates
            let dates = config.computeSpecificDates(using: phase.weeks)
            existing.specificDates = dates.sorted()
            existing.scheduleTypeRawValue = HabitScheduleType.specificDates.rawValue
            existing.name = config.phaseName
            existing.memo = "30分8800mロードマップの\(phase.name)フェーズ"
            try? modelContext.save()
            toastMessage = "習慣「\(existing.name)」を更新しました"
            return
        }

        let dates = config.computeSpecificDates(using: phase.weeks)
        let habit = Habit(
            name: config.phaseName,
            emoji: "🏃",
            color: "pink",
            targetDays: [],
            sortOrder: 900 + (Int(phase.id.last?.asciiValue ?? 0) % 10),
            memo: "30分8800mロードマップの\(phase.name)フェーズ",
            categoryRawValue: HabitCategory.fitness.rawValue
        )
        habit.scheduleTypeRawValue = HabitScheduleType.specificDates.rawValue
        habit.specificDates = dates.sorted()
        habit.weeklyGoal = max(1, dates.count / max(1, config.weeks))
        modelContext.insert(habit)
        config.linkedHabitID = habit.id.uuidString
        try? modelContext.save()
        toastMessage = "習慣「\(habit.name)」を作成しました"
    }

    private func habitCompletionRate(for phaseID: String) -> Double {
        guard let config = configs.first(where: { $0.phaseID == phaseID }),
              let habitID = config.linkedHabitID,
              let habit = allHabits.first(where: { $0.id.uuidString == habitID }) else {
            return -1 // no habit linked
        }
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let relevant = habit.records.filter { $0.completed && $0.date <= today }
        let totalTarget = habit.specificDates.filter { $0 <= today }.count
        guard totalTarget > 0 else { return 0 }
        return Double(relevant.count) / Double(totalTarget)
    }
}

// MARK: - Checkmark Toggle Style

struct CheckmarkToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button(action: { configuration.isOn.toggle() }) {
            Image(systemName: configuration.isOn ? "checkmark.square.fill" : "square")
                .font(.system(size: 22))
                .foregroundColor(configuration.isOn ? .green : .gray.opacity(0.4))
        }
    }
}

extension ToggleStyle where Self == CheckmarkToggleStyle {
    static var checkmark: CheckmarkToggleStyle { CheckmarkToggleStyle() }
}
