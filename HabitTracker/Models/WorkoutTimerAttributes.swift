import Foundation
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
