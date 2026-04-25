import WidgetKit
import SwiftUI
import ActivityKit

struct WorkoutTimerAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var remainingSeconds: Int
        var totalSeconds: Int
        var phase: String
        var exerciseName: String
        var setNumber: Int
        var totalSets: Int
        var isPaused: Bool
    }
    var planName: String
}

@available(iOS 16.1, *)
struct WorkoutTimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkoutTimerAttributes.self) { context in
            VStack(spacing: 12) {
                HStack {
                    Text(context.attributes.planName)
                        .font(.system(size: 14, weight: .semibold))
                    Spacer()
                    Text(context.state.phase == "work" ? "トレーニング" : "レスト")
                        .font(.system(size: 12, weight: .bold))
                        .padding(.horizontal, 8).padding(.vertical, 2)
                        .background(context.state.phase == "work" ? Color.blue : Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(4)
                }
                HStack(spacing: 20) {
                    Text(context.state.exerciseName)
                        .font(.system(size: 16, weight: .bold))
                    Spacer()
                    Text(timeString(context.state.remainingSeconds))
                        .font(.system(size: 36, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                }
                if context.state.phase == "rest" {
                    ProgressView(
                        value: Double(context.state.totalSeconds - context.state.remainingSeconds),
                        total: Double(context.state.totalSeconds)
                    )
                    .tint(.orange)
                }
            }
            .padding()
            .activityBackgroundTint(Color.black.opacity(0.6))
            .activitySystemActionForegroundColor(Color.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text(context.state.exerciseName)
                        .font(.system(size: 16, weight: .bold))
                        .lineLimit(1)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(timeString(context.state.remainingSeconds))
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(context.state.phase == "work" ? .blue : .orange)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if context.state.phase == "rest" {
                        ProgressView(
                            value: Double(context.state.totalSeconds - context.state.remainingSeconds),
                            total: Double(context.state.totalSeconds)
                        )
                        .tint(.orange)
                    } else {
                        Text("セット \(context.state.setNumber)/\(context.state.totalSets)")
                            .font(.system(size: 12))
                    }
                }
            } compactLeading: {
                Image(systemName: context.state.phase == "work" ? "figure.strengthtraining.traditional" : "timer")
                    .foregroundColor(context.state.phase == "work" ? .blue : .orange)
            } compactTrailing: {
                Text(timeString(context.state.remainingSeconds))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(context.state.phase == "work" ? .blue : .orange)
            } minimal: {
                Image(systemName: "timer")
                    .foregroundColor(.orange)
            }
        }
    }

    private func timeString(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }
}

@main
struct HabitTrackerWidgetBundle: WidgetBundle {
    var body: some Widget {
        HabitsProgressWidget()
        TodosWidget()
        if #available(iOS 16.1, *) {
            WorkoutTimerLiveActivity()
        }
    }
}
