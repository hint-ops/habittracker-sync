import Foundation
import SwiftUI
import SwiftData

@MainActor
class JournalViewModel: ObservableObject {
    @Published var entries: [JournalEntry] = []
    @Published var showAddSheet = false
    @Published var showEditSheet = false
    @Published var selectedCategoryFilter: JournalCategory? = nil
    @Published var searchText = ""
    
    // Add/Edit fields
    @Published var editingEntry: JournalEntry? = nil
    @Published var entryTitle = ""
    @Published var entryContent = ""
    @Published var entryAISummary = ""
    @Published var entryCategory: JournalCategory = .general
    @Published var entryMood: JournalMood = .neutral
    @Published var entryTags = ""
    
    var modelContext: ModelContext?
    
    func setup(context: ModelContext) {
        guard modelContext == nil else { return }
        modelContext = context
        loadEntries()
    }
    
    func loadEntries() {
        guard let modelContext else { return }
        let descriptor = FetchDescriptor<JournalEntry>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        entries = (try? modelContext.fetch(descriptor)) ?? []
    }
    
    private func save() {
        try? modelContext?.save()
        loadEntries()
    }
    
    func addEntry() {
        guard let modelContext, !entryContent.isEmpty else { return }
        let title = entryTitle.isEmpty ? autoTitle() : entryTitle
        let tags = entryTags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        
        let entry = JournalEntry(
            title: title,
            content: entryContent,
            aiSummary: entryAISummary,
            categoryRawValue: entryCategory.rawValue,
            moodRawValue: entryMood.rawValue,
            tags: tags
        )
        modelContext.insert(entry)
        save()
        resetForm()
        
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
    
    func updateEntry() {
        guard let entry = editingEntry else { return }
        entry.title = entryTitle.isEmpty ? autoTitle() : entryTitle
        entry.content = entryContent
        entry.aiSummary = entryAISummary
        entry.category = entryCategory
        entry.mood = entryMood
        entry.tags = entryTags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        entry.updatedAt = Date()
        save()
        resetForm()
    }
    
    func deleteEntry(_ entry: JournalEntry) {
        modelContext?.delete(entry)
        save()
    }
    
    func toggleFavorite(_ entry: JournalEntry) {
        entry.isFavorite.toggle()
        save()
    }
    
    func startEditing(_ entry: JournalEntry) {
        editingEntry = entry
        entryTitle = entry.title
        entryContent = entry.content
        entryAISummary = entry.aiSummary
        entryCategory = entry.category
        entryMood = entry.mood
        entryTags = entry.tags.joined(separator: ", ")
        showEditSheet = true
    }
    
    func resetForm() {
        editingEntry = nil
        entryTitle = ""
        entryContent = ""
        entryAISummary = ""
        entryCategory = .general
        entryMood = .neutral
        entryTags = ""
        showAddSheet = false
        showEditSheet = false
    }
    
    // MARK: - Filtered
    var filteredEntries: [JournalEntry] {
        var result = entries
        if let cat = selectedCategoryFilter {
            result = result.filter { $0.category == cat }
        }
        if !searchText.isEmpty {
            let q = searchText.lowercased()
            result = result.filter {
                $0.title.lowercased().contains(q) ||
                $0.content.lowercased().contains(q) ||
                $0.aiSummary.lowercased().contains(q) ||
                $0.tags.contains(where: { $0.lowercased().contains(q) })
            }
        }
        return result
    }
    
    var favoriteEntries: [JournalEntry] {
        entries.filter { $0.isFavorite }
    }
    
    // MARK: - Grouped by date
    var groupedByDate: [(String, [JournalEntry])] {
        let grouped = Dictionary(grouping: filteredEntries) { entry in
            dateKey(entry.date)
        }
        return grouped.sorted { $0.key > $1.key }
    }
    
    // MARK: - Stats
    var totalCount: Int { entries.count }
    var thisWeekCount: Int {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        return entries.filter { $0.date >= weekAgo }.count
    }
    var streak: Int {
        let cal = Calendar.current
        var current = cal.startOfDay(for: Date())
        var count = 0
        while entries.contains(where: { cal.isDate($0.date, inSameDayAs: current) }) {
            count += 1
            current = cal.date(byAdding: .day, value: -1, to: current)!
        }
        return count
    }
    
    private func autoTitle() -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M月d日のジャーナル"
        return f.string(from: Date())
    }
    
    private func dateKey(_ date: Date) -> String {
        let cal = Calendar.current
        if cal.isDateInToday(date) { return "今日" }
        if cal.isDateInYesterday(date) { return "昨日" }
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M月d日 (E)"
        return f.string(from: date)
    }

}
