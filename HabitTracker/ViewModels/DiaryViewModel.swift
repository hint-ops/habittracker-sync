import Foundation
import SwiftUI
import SwiftData

// MARK: - Diary Template
enum DiaryTemplate: String, CaseIterable {
    case threeLines = "3行日記"
    case gratitude = "感謝3つ"
    case learning = "学び"

    var emoji: String {
        switch self {
        case .threeLines: return "📝"
        case .gratitude: return "🙏"
        case .learning: return "💡"
        }
    }

    var content: String {
        switch self {
        case .threeLines:
            return """
🌅 朝の気分:


🏃 今日のハイライト:


🌙 今日の振り返り:

"""
        case .gratitude:
            return """
🙏 感謝1:


🙏 感謝2:


🙏 感謝3:

"""
        case .learning:
            return """
💡 今日学んだこと:


🔍 新しい発見:


🎯 次のアクション:

"""
        }
    }
}

@MainActor
class DiaryViewModel: ObservableObject {
    @Published var entries: [DiaryEntry] = []
    @Published var selectedDate: Date = Date()
    @Published var diaryContent: String = ""
    @Published var selectedMood: Mood = .neutral
    @Published var diaryTags: String = ""
    @Published var selectedPhotos: [Data] = []
    @Published var selectedStamps: [DiaryStamp] = []
    @Published var selectedWeather: WeatherType? = nil
    @Published var showAddSheet: Bool = false
    @Published var showStampPicker: Bool = false
    @Published var editingEntry: DiaryEntry? = nil
    @Published var showTemplatePicker: Bool = false

    // MARK: - Search & Filter
    @Published var searchText: String = ""
    @Published var moodFilter: Mood? = nil
    @Published var tagFilter: String? = nil

    var modelContext: ModelContext?

    // MARK: - Midnight Window (0-3時の前日編集対応)
    private let reflectionCutoffHour = 3

    var isMidnightWindow: Bool {
        let hour = Calendar.current.component(.hour, from: Date())
        return hour < reflectionCutoffHour
    }

    var effectiveDate: Date {
        selectedDate
    }

    var effectiveDayStart: Date {
        Calendar.current.startOfDay(for: effectiveDate)
    }
    
    func setup(context: ModelContext) {
        guard modelContext == nil else { return }
        modelContext = context
        loadEntries()
    }
    
    func loadEntries() {
        guard let modelContext else { return }
        let descriptor = FetchDescriptor<DiaryEntry>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        entries = (try? modelContext.fetch(descriptor)) ?? []
    }
    
    func saveEntries() {
        try? modelContext?.save()
        loadEntries()
    }
    
    func addEntry() {
        guard !diaryContent.isEmpty else { return }

        let tags = diaryTags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        let targetDate = effectiveDayStart

        if let editingEntry = editingEntry {
            // Update existing entry
            if let index = entries.firstIndex(where: { $0.id == editingEntry.id }) {
                entries[index].content = diaryContent
                entries[index].mood = selectedMood
                entries[index].tags = tags
                entries[index].photoData = selectedPhotos
                entries[index].stamps = selectedStamps
                entries[index].weather = selectedWeather
                entries[index].updatedAt = Date()
            }
        } else {
            // Create new entry
            let newEntry = DiaryEntry(
                date: targetDate,
                content: diaryContent,
                moodRawValue: selectedMood.rawValue,
                tags: tags,
                photoData: selectedPhotos
            )
            newEntry.stamps = selectedStamps
            newEntry.weather = selectedWeather
            modelContext?.insert(newEntry)
        }

        saveEntries()
        resetForm()

        // Haptic feedback
        let impactMed = UIImpactFeedbackGenerator(style: .medium)
        impactMed.impactOccurred()
    }

    func deleteEntry(at offsets: IndexSet) {
        guard let modelContext else { return }
        for index in offsets {
            modelContext.delete(entries[index])
        }
        saveEntries()
    }
    
    func editEntry(_ entry: DiaryEntry) {
        editingEntry = entry
        diaryContent = entry.content
        selectedMood = entry.mood
        diaryTags = entry.tags.joined(separator: ", ")
        selectedPhotos = entry.photoData
        selectedStamps = entry.stamps
        selectedWeather = entry.weather
        showAddSheet = true
    }
    
    func resetForm() {
        diaryContent = ""
        selectedMood = .neutral
        diaryTags = ""
        selectedPhotos = []
        selectedStamps = []
        selectedWeather = nil
        editingEntry = nil
        showAddSheet = false
        showStampPicker = false
        showTemplatePicker = false

    }

    // MARK: - Previous Day Prompt
    func shouldShowPreviousDayPrompt() -> Bool {
        return isMidnightWindow && editingEntry == nil
    }

    // MARK: - Template Insertion
    func insertTemplate(_ template: DiaryTemplate) {
        let templateContent = template.content

        if diaryContent.isEmpty {
            // 空の場合はテンプレート全体を挿入
            diaryContent = templateContent
        } else {
            // 既存本文がある場合は末尾に追記
            diaryContent += "\n\n" + templateContent
        }
    }
    
    func addStamp(_ emoji: String, x: Double, y: Double) {
        let stamp = DiaryStamp(emoji: emoji, x: x, y: y)
        selectedStamps.append(stamp)
    }
    
    func removeStamp(at index: Int) {
        selectedStamps.remove(at: index)
    }
    
    func entryForDate(_ date: Date) -> DiaryEntry? {
        entries.first { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }
    
    var filteredEntries: [DiaryEntry] {
        entries.sorted { $0.date > $1.date }.filter { entry in
            let matchesSearch = searchText.isEmpty || entry.content.localizedCaseInsensitiveContains(searchText)
            let matchesMood = moodFilter == nil || entry.mood == moodFilter
            let matchesTag = tagFilter == nil || entry.tags.contains(tagFilter!)
            return matchesSearch && matchesMood && matchesTag
        }
    }

    var groupedEntries: [(month: String, entries: [DiaryEntry])] {
        let grouped = Dictionary(grouping: filteredEntries) { entry in
            let f = DateFormatter()
            f.locale = Locale(identifier: "ja_JP")
            f.dateFormat = "yyyy年M月"
            return f.string(from: entry.date)
        }
        return grouped.sorted { $0.key > $1.key }.map { (month: $0.key, entries: $0.value) }
    }

    var allTags: [String] {
        Array(Set(entries.flatMap { $0.tags })).sorted()
    }

    var moodDistribution: [Mood: Int] {
        var distribution: [Mood: Int] = [:]
        for entry in entries {
            distribution[entry.mood, default: 0] += 1
        }
        return distribution
    }
}
