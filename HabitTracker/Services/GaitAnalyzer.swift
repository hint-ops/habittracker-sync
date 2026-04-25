import Foundation
import CoreMotion
import Combine
import SwiftUI

/// ランニング中の歩容（ガイト）解析。スマホを腰ポケットに入れた想定で
/// CMDeviceMotion から鉛直方向の加速度ピークを検出し、着地衝撃・左右差・
/// ケイデンスの微細解析を行う。
@MainActor
final class GaitAnalyzer: ObservableObject {

    // MARK: - Public (published metrics)

    /// 最新 ~3秒ぶんの鉛直加速度波形 (g単位、正は下向き衝撃)
    @Published var waveform: [GaitSample] = []
    /// 直近20歩ぶんのピーク (着地衝撃)
    @Published var recentPeaks: [ImpactPeak] = []
    /// 左右それぞれの平均衝撃 (G)
    @Published var leftAvgImpactG: Double = 0
    @Published var rightAvgImpactG: Double = 0
    /// 左右バランス (0.5 が完全対称、>0.5 は右優位)
    @Published var rightRatio: Double = 0.5
    /// 直近 4歩から算出した瞬間ケイデンス (spm)
    @Published var instantCadenceSPM: Double = 0
    /// 非対称度 (0〜1)。0が完璧、0.2 以上で要注意
    @Published var asymmetryIndex: Double = 0
    /// 分析が十分なサンプルを得ているか
    @Published var hasEnoughData: Bool = false

    // MARK: - Private

    #if os(iOS)
    private let motionManager = CMMotionManager()
    #endif
    private let queue = OperationQueue()

    // Peak detection state
    private var lastPeakTime: TimeInterval = 0
    private var lastPeakValue: Double = 0
    private var startAbsoluteTime: TimeInterval = 0
    /// 交互判定のための「直前の足」
    private var lastFoot: Foot = .right   // 最初の片方を右と仮定。数歩で自己補正
    private let minStepIntervalSec: Double = 0.22  // ~270 spm まで許容
    private let maxStepIntervalSec: Double = 1.0   // <60 spm 以下は無視
    private let peakThresholdG: Double = 0.35      // 閾値G (userAcceleration は重力除外済、着地で 0.5-2G)

    // Rolling buffer
    private let waveformWindowSec: Double = 3.0
    private let impactWindowSize: Int = 30  // 30歩 ≒ 10秒

    // MARK: - Control

    func start() {
        #if os(iOS)
        reset()
        guard motionManager.isDeviceMotionAvailable else { return }
        queue.maxConcurrentOperationCount = 1
        queue.qualityOfService = .userInteractive
        motionManager.deviceMotionUpdateInterval = 1.0 / 50.0  // 50Hz
        startAbsoluteTime = ProcessInfo.processInfo.systemUptime

        motionManager.startDeviceMotionUpdates(using: .xArbitraryZVertical, to: queue) { [weak self] motion, _ in
            guard let motion = motion else { return }
            // xArbitraryZVertical 参照座標: z軸が常に鉛直上方向。
            // userAcceleration は重力除外済み、z成分で鉛直衝撃を得る。
            // 着地瞬間は体が下方向に加速されるので z は負、上下動の最大は着地→体を押し上げる瞬間に正ピーク。
            // 簡便に |z| のピークを使用する。
            let zAccel = motion.userAcceleration.z
            let t = ProcessInfo.processInfo.systemUptime

            Task { @MainActor [weak self] in
                self?.ingest(sample: zAccel, time: t)
            }
        }
        #endif
    }

    func stop() {
        #if os(iOS)
        if motionManager.isDeviceMotionActive {
            motionManager.stopDeviceMotionUpdates()
        }
        #endif
    }

    func reset() {
        waveform.removeAll(keepingCapacity: true)
        recentPeaks.removeAll(keepingCapacity: true)
        leftAvgImpactG = 0
        rightAvgImpactG = 0
        rightRatio = 0.5
        instantCadenceSPM = 0
        asymmetryIndex = 0
        hasEnoughData = false
        lastPeakTime = 0
        lastPeakValue = 0
        lastFoot = .right
    }

    // MARK: - Ingest

    private func ingest(sample z: Double, time t: Double) {
        let relT = t - startAbsoluteTime
        // Use magnitude of vertical acceleration (impact = |z| peak)
        let mag = abs(z)

        // Append to waveform buffer, trim old samples
        waveform.append(GaitSample(t: relT, g: z))
        let cutoff = relT - waveformWindowSec
        if let idx = waveform.firstIndex(where: { $0.t >= cutoff }), idx > 0 {
            waveform.removeFirst(idx)
        }

        // Simple peak detection: magnitude exceeds threshold & time since last >= min interval
        if mag > peakThresholdG {
            let dt = t - lastPeakTime
            if dt >= minStepIntervalSec {
                registerPeak(magnitude: mag, absTime: t, relTime: relT)
                lastPeakTime = t
                lastPeakValue = mag
            } else if mag > lastPeakValue {
                // Same step cluster; update to higher peak
                lastPeakValue = mag
                if let last = recentPeaks.last, last.absTime == lastPeakTime {
                    recentPeaks.removeLast()
                    registerPeak(magnitude: mag, absTime: t, relTime: relT, replacing: true)
                }
            }
        }
    }

    private func registerPeak(magnitude: Double, absTime: Double, relTime: Double, replacing: Bool = false) {
        // Alternate feet each step
        let foot: Foot
        if replacing, let last = recentPeaks.last {
            foot = last.foot
        } else {
            foot = (lastFoot == .left) ? .right : .left
            lastFoot = foot
        }
        let peak = ImpactPeak(absTime: absTime, relTime: relTime, impactG: magnitude, foot: foot)
        recentPeaks.append(peak)
        if recentPeaks.count > impactWindowSize {
            recentPeaks.removeFirst(recentPeaks.count - impactWindowSize)
        }
        recomputeMetrics()
    }

    private func recomputeMetrics() {
        guard recentPeaks.count >= 4 else {
            hasEnoughData = false
            return
        }
        hasEnoughData = true

        // Cadence: average interval of last 4 peaks
        let last4 = recentPeaks.suffix(5)
        if last4.count >= 2 {
            let times = last4.map { $0.absTime }
            let intervals = zip(times.dropFirst(), times).map { $0 - $1 }
            let avgInterval = intervals.reduce(0, +) / Double(intervals.count)
            if avgInterval > 0.1 && avgInterval < 1.5 {
                instantCadenceSPM = 60.0 / avgInterval
            }
        }

        // Left / Right averages
        let lefts = recentPeaks.filter { $0.foot == .left }.map { $0.impactG }
        let rights = recentPeaks.filter { $0.foot == .right }.map { $0.impactG }
        if !lefts.isEmpty { leftAvgImpactG = lefts.reduce(0, +) / Double(lefts.count) }
        if !rights.isEmpty { rightAvgImpactG = rights.reduce(0, +) / Double(rights.count) }
        let total = leftAvgImpactG + rightAvgImpactG
        if total > 0 {
            rightRatio = rightAvgImpactG / total
            asymmetryIndex = abs(rightAvgImpactG - leftAvgImpactG) / total
        }
    }
}

// MARK: - Supporting Types

enum Foot: String, Codable { case left, right }

struct GaitSample: Identifiable {
    let id = UUID()
    let t: Double   // 秒（開始からの相対）
    let g: Double   // 鉛直加速度 (g単位、userAccelerationそのまま)
}

struct ImpactPeak: Identifiable {
    let id = UUID()
    let absTime: Double
    let relTime: Double
    let impactG: Double
    let foot: Foot
}

// MARK: - Cadence Zone

enum CadenceZone: String {
    case low       // <160
    case moderate  // 160-170
    case optimal   // 170-180
    case high      // 180-195
    case veryHigh  // >195

    static func from(spm: Double) -> CadenceZone {
        switch spm {
        case ..<160: return .low
        case 160..<170: return .moderate
        case 170..<180: return .optimal
        case 180..<195: return .high
        default: return .veryHigh
        }
    }

    var color: Color {
        switch self {
        case .low: return .red
        case .moderate: return .orange
        case .optimal: return .green
        case .high: return .mint
        case .veryHigh: return .yellow
        }
    }

    var label: String {
        switch self {
        case .low: return "低ピッチ"
        case .moderate: return "やや低"
        case .optimal: return "最適"
        case .high: return "高ピッチ"
        case .veryHigh: return "非常に高"
        }
    }

    var advice: String {
        switch self {
        case .low: return "ピッチが低く接地時間が長め。歩幅を少し狭めて回転を上げると効率的です"
        case .moderate: return "もう少しピッチを上げると衝撃が分散します"
        case .optimal: return "理想的なピッチ帯。このリズムを維持しましょう"
        case .high: return "よいペース。疲労しすぎないよう呼吸と相談"
        case .veryHigh: return "ピッチ過多。歩幅を活かすとスピードが伸びる可能性"
        }
    }
}
