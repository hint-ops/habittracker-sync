import Foundation
import SwiftUI
import SwiftData

// MARK: - Study Support Models
/// 大学の時間割・TODO管理・学習サポート機能

// MARK: - Course/Timetable Models (SwiftData対応)
@Model
final class Course {
    var id: UUID
    var name: String
    var code: String
    var instructor: String?
    var location: String?
    var colorHex: String // For UI color coding
    @Relationship(deleteRule: .cascade) var schedules: [CourseSchedule]?
    var creditHours: Int?
    var syllabusURL: String?

    init(id: UUID = UUID(), name: String, code: String, instructor: String? = nil,
         location: String? = nil, colorHex: String = "#4A90D9",
         schedules: [CourseSchedule] = [], creditHours: Int? = nil,
         syllabusURL: String? = nil) {
        self.id = id
        self.name = name
        self.code = code
        self.instructor = instructor
        self.location = location
        self.colorHex = colorHex
        self.schedules = schedules
        self.creditHours = creditHours
        self.syllabusURL = syllabusURL
    }

    @Transient
    var color: Color {
        Color(hex: colorHex)
    }
}

@Model
final class CourseSchedule {
    var id: UUID
    var dayOfWeek: Int // 1 = Sunday, 2 = Monday, ... 7 = Saturday (Calendar component)
    var startTime: String // "HH:MM" format
    var endTime: String // "HH:MM" format
    var isActive: Bool
    var period: Int // 1-6 (period number in the schedule)

    init(id: UUID = UUID(), dayOfWeek: Int, startTime: String, endTime: String, isActive: Bool = true, period: Int = 1) {
        self.id = id
        self.dayOfWeek = dayOfWeek
        self.startTime = startTime
        self.endTime = endTime
        self.isActive = isActive
        self.period = period
    }

    @Transient
    var startDateComponents: DateComponents {
        let parts = startTime.split(separator: ":")
        var comp = DateComponents()
        comp.hour = Int(parts[0]) ?? 0
        comp.minute = Int(parts[1]) ?? 0
        return comp
    }

    @Transient
    var displayDay: String {
        switch dayOfWeek {
        case 1: return "日"
        case 2: return "月"
        case 3: return "火"
        case 4: return "水"
        case 5: return "木"
        case 6: return "金"
        case 7: return "土"
        default: return "?"
        }
    }

    @Transient
    var timeRange: String {
        "\(startTime) - \(endTime)"
    }

    // Standard period time slots (Japanese university standard)
    static let periodTimes: [(start: String, end: String)] = [
        ("09:00", "10:30"),  // 1限
        ("10:45", "12:15"),  // 2限
        ("13:00", "14:30"),  // 3限
        ("14:45", "16:15"),  // 4限
        ("16:30", "18:00"),  // 5限
        ("18:10", "19:40")   // 6限
    ]
}

// MARK: - Default Courses Data (画像の時間割を初期データとして)
struct DefaultCourseData {
    static let courses: [(name: String, code: String, location: String, color: String, day: Int, period: Int)] = [
        // 火曜日
        ("化学A (学門ABCD) / (旧学門J14)", "CHEM-A", "J14", "#FF6B6B", 3, 2),
        ("宇宙科学", "SPACE-1", "DB203", "#4ECDC4", 3, 3),
        ("ドイツ語1", "GERM-1", "D204", "#FFE66D", 3, 5),

        // 水曜日
        ("物理学A", "PHY-A", "DB202", "#FF6B6B", 4, 1),
        ("数学2A", "MATH-2A", "33", "#FF6B6B", 4, 2),
        ("理工学概論", "ENG-INTRO", "613,614", "#FF6B6B", 4, 3),
        ("英語スピーキング2", "ENG-SPK", "J433A", "#4ECDC4", 4, 4),

        // 木曜日
        ("経済学I", "ECON-1", "39", "#4ECDC4", 5, 3),
        ("倫理学I", "ETHICS-1", "J21", "#4ECDC4", 5, 4),
        ("ドイツ語2", "GERM-2", "J436A", "#FFE66D", 5, 5),

        // 金曜日
        ("物理学A", "PHY-A", "DB202", "#FF6B6B", 6, 1),
        ("情報学基礎", "INFO-BASIC", "DB202", "#FF6B6B", 6, 2),
        ("英語1", "ENG-1", "331", "#FF6B6B", 6, 3),

        // 月曜日
        ("哲学I", "PHIL-1", "614", "#4ECDC4", 2, 4),
        ("数学3A (学門C) / (旧学門2)", "MATH-3A", "13", "#FF6B6B", 2, 5),
    ]

    static func createDefaultCourses() -> [Course] {
        return courses.map { data in
            let schedule = CourseSchedule(
                dayOfWeek: data.day,
                startTime: CourseSchedule.periodTimes[data.period - 1].start,
                endTime: CourseSchedule.periodTimes[data.period - 1].end,
                isActive: true,
                period: data.period
            )
            return Course(
                name: data.name,
                code: data.code,
                instructor: nil,
                location: data.location,
                colorHex: data.color,
                schedules: [schedule],
                creditHours: nil,
                syllabusURL: nil
            )
        }
    }
}

// MARK: - Study Session Tracking
struct StudySession: Identifiable, Codable {
    let id: UUID
    var date: Date
    var courseID: UUID? // Associated course
    var courseName: String?
    var subject: String
    var duration: Int // minutes
    var notes: String
    var focusRating: Int // 1-5
    var location: String?
    var tags: [String]

    init(id: UUID = UUID(), date: Date = Date(), courseID: UUID? = nil,
         courseName: String? = nil, subject: String, duration: Int,
         notes: String = "", focusRating: Int = 3, location: String? = nil,
         tags: [String] = []) {
        self.id = id
        self.date = date
        self.courseID = courseID
        self.courseName = courseName
        self.subject = subject
        self.duration = duration
        self.notes = notes
        self.focusRating = focusRating
        self.location = location
        self.tags = tags
    }
}

// MARK: - App Configuration
struct StudySupportConfig: Codable {
    var timetableNotificationsEnabled: Bool
    var assignmentNotificationsEnabled: Bool
    var notifyBeforeMinutes: Int // minutes before class
    var defaultCourseDuration: Int // minutes
    var penmarkURL: String?  // Added for compatibility
    var penmarkLastSync: Date?  // Added for compatibility
    var universityEmail: String?  // Added for compatibility
    var autoExtractTodos: Bool  // Added for compatibility
    var gmailLastSync: Date?  // Added for compatibility

    static let `default` = StudySupportConfig(
        timetableNotificationsEnabled: true,
        assignmentNotificationsEnabled: true,
        notifyBeforeMinutes: 15,
        defaultCourseDuration: 90,
        penmarkURL: nil,
        penmarkLastSync: nil,
        universityEmail: nil,
        autoExtractTodos: false,
        gmailLastSync: nil
    )
}

// MARK: - Gmail Task Models
struct GmailTask: Identifiable, Codable {
    let id: UUID
    var subject: String
    var sender: String
    var snippet: String
    var type: GmailTaskType
    var deadline: Date?
    var isCompleted: Bool
    var gmailMessageID: String?
    var addedToTodos: Bool
    var courseName: String?  // Added for compatibility
    var extractedText: String?  // Added for compatibility
    var isProcessed: Bool {  // Computed property for compatibility
        get { addedToTodos }
        set { addedToTodos = newValue }
    }
    var taskType: GmailTaskType {  // Computed property for compatibility
        get { type }
        set { type = newValue }
    }

    init(id: UUID = UUID(), subject: String, sender: String, snippet: String,
         type: GmailTaskType = .unknown, deadline: Date? = nil,
         isCompleted: Bool = false, gmailMessageID: String? = nil, addedToTodos: Bool = false,
         courseName: String? = nil, extractedText: String? = nil) {
        self.id = id
        self.subject = subject
        self.sender = sender
        self.snippet = snippet
        self.type = type
        self.deadline = deadline
        self.isCompleted = isCompleted
        self.gmailMessageID = gmailMessageID
        self.addedToTodos = addedToTodos
        self.courseName = courseName
        self.extractedText = extractedText
    }
}

enum GmailTaskType: String, Codable, CaseIterable {
    case assignment = "assignment"
    case exam = "exam"
    case announcement = "announcement"
    case meeting = "meeting"
    case report = "report"  // Added for compatibility
    case presentation = "presentation"
    case quiz = "quiz"
    case unknown = "unknown"

    var displayName: String {
        switch self {
        case .assignment: return "課題"
        case .exam: return "試験"
        case .announcement: return "連絡"
        case .meeting: return "打ち合わせ"
        case .report: return "レポート"
        case .presentation: return "発表"
        case .quiz: return "クイズ"
        case .unknown: return "その他"
        }
    }

    var color: Color {
        switch self {
        case .assignment: return .blue
        case .exam: return .red
        case .announcement: return .orange
        case .meeting: return .purple
        case .report: return .green
        case .presentation: return .cyan
        case .quiz: return .yellow
        case .unknown: return .gray
        }
    }

    var icon: String {
        switch self {
        case .assignment: return "doc.text"
        case .exam: return "pencil.and.ruler"
        case .announcement: return "megaphone"
        case .meeting: return "person.2"
        case .report: return "doc.text.fill"
        case .presentation: return "person.wave.2.fill"
        case .quiz: return "checkmark.circle.fill"
        case .unknown: return "questionmark.circle"
        }
    }
}

// MARK: - Helper Extensions
extension Color {
    func toHex() -> String {
        #if canImport(UIKit)
        let uic = UIColor(self)
        #elseif canImport(AppKit)
        let uic = NSColor(self)
        #endif
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        uic.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return String(format: "%02X%02X%02X", Int(red * 255), Int(green * 255), Int(blue * 255))
    }
}
