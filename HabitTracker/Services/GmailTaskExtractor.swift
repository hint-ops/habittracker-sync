import Foundation
import NaturalLanguage
import SwiftUI
import SwiftData

// MARK: - Gmail Task Extractor
/// メールから課題・期限情報を自動抽出
class GmailTaskExtractor {
    static let shared = GmailTaskExtractor()

    // 課題・期限に関連するキーワードパターン
    let taskKeywords = [
        "課題", "提出", "期限", "締切", "〆切",
        "assignment", "deadline", "due", "submit",
        "レポート", "report", "課題提出",
        "テスト", "試験", "exam", "test", "quiz",
        "小テスト", "中間テスト", "期末テスト"
    ]

    // 日付パターンの正規表現
    let datePatterns: [NSRegularExpression] = [
        // 日本語日付: 2024年4月15日、4/15、4月15日
        try! NSRegularExpression(pattern: "(20\\d{2})年(\\d{1,2})月(\\d{1,2})日", options: []),
        try! NSRegularExpression(pattern: "(\\d{1,2})[/-](\\d{1,2})", options: []),
        try! NSRegularExpression(pattern: "(\\d{1,2})月(\\d{1,2})日", options: []),
        // 英語日付: April 15, 2024、04/15/2024
        try! NSRegularExpression(pattern: "(\\d{1,2})[/-](\\d{1,2})[/-](20\\d{2})", options: []),
        try! NSRegularExpression(pattern: "(\\d{4})[/-](\\d{1,2})[/-](\\d{1,2})", options: []),
        // 相対日付: 来週月曜、明日、明後日
        try! NSRegularExpression(pattern: "来週(月|火|水|木|金|土|日)曜", options: []),
    ]

    // MARK: - Extract Tasks from Email
    func extractTasks(from email: GmailMessageDetail) -> [ExtractedTask] {
        var tasks: [ExtractedTask] = []

        let subject = email.subject
        let body = email.bodyText
        let fullText = subject + " " + body

        // 1. Check if email contains task keywords
        let isTaskRelated = taskKeywords.contains { keyword in
            fullText.localizedCaseInsensitiveContains(keyword)
        }

        guard isTaskRelated else { return [] }

        // 2. Extract deadline dates
        let deadlines = extractDates(from: fullText, emailDate: email.date)

        // 3. Determine task type
        let taskType = determineTaskType(from: fullText)

        // 4. Extract course name
        let courseName = extractCourseName(from: subject, body: body)

        // 5. Create task for each deadline found
        for deadline in deadlines {
            let task = ExtractedTask(
                id: UUID(),
                emailId: email.id,
                subject: subject,
                sender: extractSenderName(from: email.from),
                courseName: courseName,
                deadline: deadline,
                taskType: taskType,
                description: generateDescription(from: body, maxLength: 200),
                emailDate: email.date,
                confidence: calculateConfidence(subject: subject, body: body, hasDeadline: true),
                extractedText: extractRelevantSection(from: body)
            )
            tasks.append(task)
        }

        // If no deadline found but task-related, create task with no deadline
        if tasks.isEmpty {
            let task = ExtractedTask(
                id: UUID(),
                emailId: email.id,
                subject: subject,
                sender: extractSenderName(from: email.from),
                courseName: courseName,
                deadline: nil,
                taskType: taskType,
                description: generateDescription(from: body, maxLength: 200),
                emailDate: email.date,
                confidence: calculateConfidence(subject: subject, body: body, hasDeadline: false),
                extractedText: extractRelevantSection(from: body)
            )
            tasks.append(task)
        }

        return tasks
    }

    // MARK: - Date Extraction
    private func extractDates(from text: String, emailDate: Date) -> [Date] {
        var dates: [Date] = []
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())

        // Pattern 1: 2024年4月15日
        if let regex = try? NSRegularExpression(pattern: "(20\\d{2})年(\\d{1,2})月(\\d{1,2})日", options: []),
           let match = regex.firstMatch(in: text, options: [], range: NSRange(location: 0, length: text.utf16.count)) {
            let year = extractNumber(from: text, at: match.range(at: 1))
            let month = extractNumber(from: text, at: match.range(at: 2))
            let day = extractNumber(from: text, at: match.range(at: 3))
            if let date = calendar.date(from: DateComponents(year: year, month: month, day: day)) {
                dates.append(date)
            }
        }

        // Pattern 2: 4/15 or 4-15
        if let regex = try? NSRegularExpression(pattern: "(\\d{1,2})[/-](\\d{1,2})", options: []),
           let match = regex.firstMatch(in: text, options: [], range: NSRange(location: 0, length: text.utf16.count)) {
            let month = extractNumber(from: text, at: match.range(at: 1))
            let day = extractNumber(from: text, at: match.range(at: 2))
            if let date = calendar.date(from: DateComponents(year: currentYear, month: month, day: day)) {
                dates.append(date)
            }
        }

        // Pattern 3: 4月15日
        if let regex = try? NSRegularExpression(pattern: "(\\d{1,2})月(\\d{1,2})日", options: []),
           let match = regex.firstMatch(in: text, options: [], range: NSRange(location: 0, length: text.utf16.count)) {
            let month = extractNumber(from: text, at: match.range(at: 1))
            let day = extractNumber(from: text, at: match.range(at: 2))
            if let date = calendar.date(from: DateComponents(year: currentYear, month: month, day: day)) {
                dates.append(date)
            }
        }

        // Pattern 4: 来週月曜日 etc.
        if let regex = try? NSRegularExpression(pattern: "来週(月|火|水|木|金|土|日)曜", options: []),
           let match = regex.firstMatch(in: text, options: [], range: NSRange(location: 0, length: text.utf16.count)) {
            let dayString = (text as NSString).substring(with: match.range(at: 1))
            let weekday = japaneseWeekdayToNumber(dayString)

            // Find next occurrence of this weekday
            if let nextDate = nextWeekday(weekday: weekday, from: emailDate) {
                dates.append(nextDate)
            }
        }

        // Pattern 5: "明日" (tomorrow)
        if text.localizedCaseInsensitiveContains("明日") {
            if let tomorrow = calendar.date(byAdding: .day, value: 1, to: emailDate) {
                dates.append(tomorrow)
            }
        }

        // Pattern 6: "明後日" (day after tomorrow)
        if text.localizedCaseInsensitiveContains("明後日") {
            if let dayAfter = calendar.date(byAdding: .day, value: 2, to: emailDate) {
                dates.append(dayAfter)
            }
        }

        // Remove duplicates and sort
        return Array(Set(dates.map { calendar.startOfDay(for: $0) })).sorted()
    }

    private func extractNumber(from text: String, at range: NSRange) -> Int {
        guard range.location != NSNotFound,
              let swiftRange = Range(range, in: text) else { return 0 }
        return Int(text[swiftRange]) ?? 0
    }

    private func japaneseWeekdayToNumber(_ day: String) -> Int {
        switch day {
        case "日": return 1
        case "月": return 2
        case "火": return 3
        case "水": return 4
        case "木": return 5
        case "金": return 6
        case "土": return 7
        default: return 1
        }
    }

    private func nextWeekday(weekday: Int, from date: Date) -> Date? {
        let calendar = Calendar.current
        let currentWeekday = calendar.component(.weekday, from: date)

        var daysToAdd = weekday - currentWeekday
        if daysToAdd <= 0 {
            daysToAdd += 7
        }
        daysToAdd += 7 // Next week

        return calendar.date(byAdding: .day, value: daysToAdd, to: date)
    }

    // MARK: - Task Type Determination
    private func determineTaskType(from text: String) -> GmailTaskType {
        let lowerText = text.lowercased()

        if lowerText.contains("試験") || lowerText.contains("テスト") || lowerText.contains("exam") {
            return .exam
        } else if lowerText.contains("レポート") || lowerText.contains("report") {
            return .report
        } else if lowerText.contains("発表") || lowerText.contains("プレゼン") || lowerText.contains("presentation") {
            return .presentation
        } else if lowerText.contains("クイズ") || lowerText.contains("quiz") {
            return .quiz
        } else if lowerText.contains("打ち合わせ") || lowerText.contains("meeting") {
            return .meeting
        } else if lowerText.contains("課題") || lowerText.contains("assignment") || lowerText.contains("提出") {
            return .assignment
        }

        return .unknown
    }

    // MARK: - Course Name Extraction
    private func extractCourseName(from subject: String, body: String) -> String? {
        // Common patterns for course names in Japanese universities
        let patterns = [
            "【([^】]+)",  // 【授業名】
            "\\[([^\\]]+)\\]",  // [授業名]
            "『([^』]+)』",  // 『授業名』
            "「([^」]+)」",  // 「授業名」
        ]

        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: []),
               let match = regex.firstMatch(in: subject, options: [], range: NSRange(location: 0, length: subject.utf16.count)) {
                let range = match.range(at: 1)
                if range.location != NSNotFound,
                   let swiftRange = Range(range, in: subject) {
                    return String(subject[swiftRange])
                }
            }
        }

        // Try to find course-like patterns in subject
        let courseIndicators = ["基礎", "概論", "論", "学", "実習", "演習"]
        for indicator in courseIndicators {
            if let range = subject.range(of: indicator) {
                // Extract surrounding context (up to 10 chars before and after)
                let startIndex = subject.index(range.lowerBound, offsetBy: -10, limitedBy: subject.startIndex) ?? subject.startIndex
                let endIndex = subject.index(range.upperBound, offsetBy: 10, limitedBy: subject.endIndex) ?? subject.endIndex
                return String(subject[startIndex..<endIndex])
            }
        }

        return nil
    }

    private func extractSenderName(from fromField: String) -> String {
        // Extract name from "Name <email@example.com>" format
        if let regex = try? NSRegularExpression(pattern: "^([^<]+)", options: []),
           let match = regex.firstMatch(in: fromField, options: [], range: NSRange(location: 0, length: fromField.utf16.count)) {
            let range = match.range(at: 1)
            if range.location != NSNotFound,
               let swiftRange = Range(range, in: fromField) {
                return String(fromField[swiftRange]).trimmingCharacters(in: .whitespaces)
            }
        }
        return fromField
    }

    private func extractRelevantSection(from body: String) -> String {
        // Extract sentences containing task keywords
        let sentences = body.components(separatedBy: ["\n", "。", "．", "."])
        var relevantSentences: [String] = []

        for sentence in sentences {
            let trimmed = sentence.trimmingCharacters(in: .whitespaces)
            if taskKeywords.contains(where: { trimmed.localizedCaseInsensitiveContains($0) }) {
                relevantSentences.append(trimmed)
            }
        }

        return relevantSentences.prefix(3).joined(separator: "。 ")
    }

    private func generateDescription(from body: String, maxLength: Int) -> String {
        let cleaned = body
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespaces)

        if cleaned.count <= maxLength {
            return cleaned
        }

        return String(cleaned.prefix(maxLength)) + "..."
    }

    private func calculateConfidence(subject: String, body: String, hasDeadline: Bool) -> TaskConfidence {
        var score = 0

        // Keywords in subject (high weight)
        for keyword in taskKeywords {
            if subject.localizedCaseInsensitiveContains(keyword) {
                score += 3
            }
        }

        // Keywords in body
        for keyword in taskKeywords {
            if body.localizedCaseInsensitiveContains(keyword) {
                score += 1
            }
        }

        // Has deadline
        if hasDeadline {
            score += 2
        }

        // From educational domain
        if body.localizedCaseInsensitiveContains("ac.jp") ||
           body.localizedCaseInsensitiveContains("edu") {
            score += 2
        }

        if score >= 8 {
            return .high
        } else if score >= 4 {
            return .medium
        } else {
            return .low
        }
    }
}

// MARK: - Extracted Task Model
struct ExtractedTask: Identifiable {
    let id: UUID
    let emailId: String
    let subject: String
    let sender: String
    let courseName: String?
    let deadline: Date?
    let taskType: GmailTaskType
    let description: String
    let emailDate: Date
    let confidence: TaskConfidence
    let extractedText: String
}

enum TaskConfidence: String {
    case high = "high"
    case medium = "medium"
    case low = "low"

    var displayName: String {
        switch self {
        case .high: return "高"
        case .medium: return "中"
        case .low: return "低"
        }
    }

    var color: Color {
        switch self {
        case .high: return .green
        case .medium: return .orange
        case .low: return .red
        }
    }
}

// MARK: - SwiftData Model for Gmail Tasks
@Model
final class GmailTaskItem {
    var id: UUID
    var emailId: String
    var subject: String
    var sender: String
    var courseName: String?
    var deadline: Date?
    var taskTypeRaw: String
    var extractedDescription: String
    var emailDate: Date
    var isProcessed: Bool
    var isConvertedToTodo: Bool
    var relatedTodoId: UUID?
    var createdAt: Date
    var confidenceRaw: String

    init(id: UUID = UUID(), emailId: String, subject: String, sender: String,
         courseName: String? = nil, deadline: Date? = nil, taskType: GmailTaskType,
         extractedDescription: String, emailDate: Date, confidence: TaskConfidence) {
        self.id = id
        self.emailId = emailId
        self.subject = subject
        self.sender = sender
        self.courseName = courseName
        self.deadline = deadline
        self.taskTypeRaw = taskType.rawValue
        self.extractedDescription = extractedDescription
        self.emailDate = emailDate
        self.isProcessed = false
        self.isConvertedToTodo = false
        self.createdAt = Date()
        self.confidenceRaw = confidence.rawValue
    }

    @Transient
    var taskType: GmailTaskType {
        GmailTaskType(rawValue: taskTypeRaw) ?? .unknown
    }

    @Transient
    var confidence: TaskConfidence {
        TaskConfidence(rawValue: confidenceRaw) ?? .medium
    }

    @Transient
    var isNearDeadline: Bool {
        guard let deadline = deadline else { return false }
        let daysUntil = Calendar.current.dateComponents([.day], from: Date(), to: deadline).day ?? 0
        return daysUntil <= 3 && daysUntil >= 0
    }

    @Transient
    var isOverdue: Bool {
        guard let deadline = deadline else { return false }
        return Date() > deadline
    }
}
