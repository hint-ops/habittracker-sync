import Foundation
import SwiftUI
import SwiftData

@MainActor
class PackingListViewModel: ObservableObject {
    @Published var packingLists: [PackingList] = []
    @Published var showAddSheet: Bool = false
    @Published var showTemplateSheet: Bool = false
    
    // New list fields
    @Published var newTitle: String = ""
    @Published var newEmoji: String = "🎒"
    @Published var newTemplate: PackingListTemplate = .custom
    @Published var newEventDate: Date = Date()
    @Published var hasEventDate: Bool = false
    
    // Add item fields
    @Published var newItemName: String = ""
    @Published var newItemCategory: PackingItemCategory = .other
    
    var modelContext: ModelContext?
    
    func setup(context: ModelContext) {
        guard modelContext == nil else { return }
        modelContext = context
        loadPackingLists()
    }
    
    func loadPackingLists() {
        guard let modelContext else { return }
        let descriptor = FetchDescriptor<PackingList>(
            predicate: #Predicate<PackingList> { !$0.isArchived },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        packingLists = (try? modelContext.fetch(descriptor)) ?? []
    }
    
    func save() {
        try? modelContext?.save()
        loadPackingLists()
    }
    
    // MARK: - CRUD Operations
    
    func createFromTemplate(_ template: PackingListTemplate) {
        guard let modelContext else { return }
        
        let list = PackingList(
            title: template == .custom ? newTitle : template.displayName,
            emoji: template.emoji,
            templateTypeRawValue: template.rawValue,
            eventDate: hasEventDate ? newEventDate : nil
        )
        
        modelContext.insert(list)
        
        // Add default items
        for (index, item) in template.defaultItems.enumerated() {
            let packingItem = PackingItem(
                name: item.name,
                categoryRawValue: item.category.rawValue,
                sortOrder: index
            )
            list.items.append(packingItem)
        }
        
        save()
        resetNewFields()
        
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
    }
    
    func createCustomList() {
        guard let modelContext, !newTitle.isEmpty else { return }
        
        let list = PackingList(
            title: newTitle,
            emoji: newEmoji,
            templateTypeRawValue: PackingListTemplate.custom.rawValue,
            eventDate: hasEventDate ? newEventDate : nil
        )
        
        modelContext.insert(list)
        save()
        resetNewFields()
        
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
    }
    
    func deleteList(_ list: PackingList) {
        modelContext?.delete(list)
        save()
        
        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.success)
    }
    
    func archiveList(_ list: PackingList) {
        list.isArchived = true
        save()
    }
    
    func duplicateList(_ list: PackingList) {
        guard let modelContext else { return }
        
        let newList = PackingList(
            title: "\(list.title) (コピー)",
            emoji: list.emoji,
            templateTypeRawValue: list.templateTypeRawValue
        )
        modelContext.insert(newList)
        
        for item in list.items {
            let newItem = PackingItem(
                name: item.name,
                categoryRawValue: item.categoryRawValue,
                sortOrder: item.sortOrder
            )
            newList.items.append(newItem)
        }
        
        save()
        
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
    }
    
    // MARK: - Item Operations
    
    func addItem(to list: PackingList) {
        guard !newItemName.isEmpty else { return }
        
        let item = PackingItem(
            name: newItemName,
            categoryRawValue: newItemCategory.rawValue,
            sortOrder: list.items.count
        )
        list.items.append(item)
        save()
        
        newItemName = ""
        
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
    }
    
    func toggleItem(_ item: PackingItem) {
        item.isChecked.toggle()
        save()
        
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
    }
    
    func deleteItem(_ item: PackingItem, from list: PackingList) {
        list.items.removeAll { $0.id == item.id }
        modelContext?.delete(item)
        save()
    }
    
    func uncheckAll(in list: PackingList) {
        for item in list.items {
            item.isChecked = false
        }
        save()
        
        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.success)
    }
    
    func checkAll(in list: PackingList) {
        for item in list.items {
            item.isChecked = true
        }
        save()
        
        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.success)
    }
    
    // MARK: - Helpers
    
    func itemsByCategory(in list: PackingList) -> [(category: PackingItemCategory, items: [PackingItem])] {
        let grouped = Dictionary(grouping: list.items) { $0.category }
        return PackingItemCategory.allCases.compactMap { cat in
            guard let items = grouped[cat], !items.isEmpty else { return nil }
            return (category: cat, items: items.sorted { $0.sortOrder < $1.sortOrder })
        }
    }
    
    private func resetNewFields() {
        newTitle = ""
        newEmoji = "🎒"
        newTemplate = .custom
        hasEventDate = false
        showAddSheet = false
        showTemplateSheet = false
    }
}
