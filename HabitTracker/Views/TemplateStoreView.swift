import SwiftUI

struct TemplateStoreView: View {
    @StateObject private var viewModel = TemplateStoreViewModel()
    @State private var selectedCategory: HabitCategory? = nil
    @State private var selectedDifficulty: TemplateDifficulty? = nil
    @State private var searchQuery = ""
    @State private var showTemplateDetail: HabitTemplate? = nil
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Search bar
                    SearchBar(text: $searchQuery)
                        .padding(.horizontal)
                    
                    // Featured section
                    if selectedCategory == nil && selectedDifficulty == nil && searchQuery.isEmpty {
                        FeaturedTemplatesSection(viewModel: viewModel)
                    }
                    
                    // Category filter
                    CategoryFilterScrollView(selectedCategory: $selectedCategory)
                    
                    // Difficulty filter
                    if selectedCategory != nil {
                        DifficultyFilterView(selectedDifficulty: $selectedDifficulty)
                    }
                    
                    // Templates grid
                    TemplatesGridView(
                        viewModel: viewModel,
                        selectedCategory: selectedCategory,
                        selectedDifficulty: selectedDifficulty,
                        searchQuery: searchQuery,
                        onTemplateTap: { template in
                            showTemplateDetail = template
                        }
                    )
                }
                .padding(.vertical)
            }
            .navigationTitle("テンプレート")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $showTemplateDetail) { template in
                TemplateDetailView(template: template)
            }
        }
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("テンプレートを検索...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}

struct FeaturedTemplatesSection: View {
    @ObservedObject var viewModel: TemplateStoreViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("おすすめ")
                    .font(.title2.bold())
                
                Spacer()
                
                Button("すべて見る") {
                    // Navigate to all templates
                }
                .font(.caption)
                .foregroundColor(.turquoise)
            }
            .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(viewModel.featuredTemplates) { template in
                        FeaturedTemplateCard(template: template)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

struct FeaturedTemplateCard: View {
    let template: HabitTemplate
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Text(template.emoji)
                    .font(.system(size: 40))
                
                Spacer()
                
                if template.premium {
                    Text("PREMIUM")
                        .font(.caption2.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(LinearGradient(colors: [.purple, .pink], startPoint: .leading, endPoint: .trailing))
                        .cornerRadius(8)
                }
            }
            
            // Title and description
            Text(template.name)
                .font(.headline)
                .lineLimit(2)
            
            Text(template.description)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(3)
            
            Spacer()
            
            // Footer
            HStack {
                Label("\(template.durationDays)日", systemImage: "calendar")
                    .font(.caption)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                    Text(String(format: "%.1f", template.rating))
                        .font(.caption.bold())
                }
            }
            .foregroundColor(.secondary)
        }
        .padding()
        .frame(width: 260, height: 200)
        .background(
            LinearGradient(
                colors: [template.difficulty.color.opacity(0.2), Color(.secondarySystemGroupedBackground)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

struct CategoryFilterScrollView: View {
    @Binding var selectedCategory: HabitCategory?
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                TemplateFilterChip(
                    title: "すべて",
                    isSelected: selectedCategory == nil,
                    color: .primary
                ) {
                    selectedCategory = nil
                }
                
                ForEach(HabitCategory.allCases, id: \.self) { category in
                    TemplateFilterChip(
                        title: category.rawValue,
                        isSelected: selectedCategory == category,
                        color: categoryColor(for: category)
                    ) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }
    
    func categoryColor(for category: HabitCategory) -> Color {
        category.color
    }
}

// MARK: - FilterChip Component
struct TemplateFilterChip: View {
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: isSelected ? .semibold : .medium))
                .foregroundColor(isSelected ? .white : color)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? color : Color(.secondarySystemGroupedBackground))
                .cornerRadius(20)
        }
        .buttonStyle(.plain)
    }
}

struct DifficultyFilterView: View {
    @Binding var selectedDifficulty: TemplateDifficulty?
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                TemplateFilterChip(
                    title: "すべてのレベル",
                    isSelected: selectedDifficulty == nil,
                    color: .gray
                ) {
                    selectedDifficulty = nil
                }
                
                ForEach(TemplateDifficulty.allCases, id: \.self) { difficulty in
                    TemplateFilterChip(
                        title: difficulty.displayName,
                        isSelected: selectedDifficulty == difficulty,
                        color: difficulty.color
                    ) {
                        selectedDifficulty = difficulty
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }
}

struct TemplatesGridView: View {
    @ObservedObject var viewModel: TemplateStoreViewModel
    let selectedCategory: HabitCategory?
    let selectedDifficulty: TemplateDifficulty?
    let searchQuery: String
    let onTemplateTap: (HabitTemplate) -> Void
    
    var filteredTemplates: [HabitTemplate] {
        var templates = viewModel.templates
        
        if let category = selectedCategory {
            templates = templates.filter { $0.category == category }
        }
        
        if let difficulty = selectedDifficulty {
            templates = templates.filter { $0.difficulty == difficulty }
        }
        
        if !searchQuery.isEmpty {
            templates = templates.filter { template in
                template.name.localizedCaseInsensitiveContains(searchQuery) ||
                template.description.localizedCaseInsensitiveContains(searchQuery) ||
                template.tags.contains { $0.localizedCaseInsensitiveContains(searchQuery) }
            }
        }
        
        return templates
    }
    
    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            ForEach(filteredTemplates) { template in
                TemplateGridCard(template: template)
                    .onTapGesture {
                        onTemplateTap(template)
                    }
            }
        }
        .padding(.horizontal)
    }
}

struct TemplateGridCard: View {
    let template: HabitTemplate
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(template.emoji)
                    .font(.system(size: 32))
                
                Spacer()
                
                if template.premium {
                    Image(systemName: "crown.fill")
                        .foregroundColor(.yellow)
                        .font(.caption)
                }
            }
            
            Text(template.name)
                .font(.system(size: 15, weight: .semibold))
                .lineLimit(2)
            
            Text(template.description)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            Spacer()
            
            HStack {
                Label("\(template.durationDays)", systemImage: "calendar")
                    .font(.caption2)
                
                Spacer()
                
                HStack(spacing: 2) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(.caption2)
                    Text(String(format: "%.1f", template.rating))
                        .font(.caption2)
                }
            }
            .foregroundColor(.secondary)
        }
        .padding()
        .frame(height: 160)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

struct TemplateDetailView: View {
    let template: HabitTemplate
    @Environment(\.dismiss) var dismiss
    @State private var showStartConfirmation = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 16) {
                        Text(template.emoji)
                            .font(.system(size: 80))
                        
                        Text(template.name)
                            .font(.system(size: 24, weight: .bold))
                            .multilineTextAlignment(.center)
                        
                        HStack(spacing: 16) {
                            Label(template.difficulty.displayName, systemImage: "barometer")
                                .font(.caption)
                            
                            Label("\(template.durationDays)日間", systemImage: "calendar")
                                .font(.caption)
                            
                            if template.premium {
                                Label("プレミアム", systemImage: "crown.fill")
                                    .font(.caption)
                                    .foregroundColor(.yellow)
                            }
                        }
                        .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                    
                    // Author section
                    AuthorSection(author: template.author)
                    
                    // Description
                    VStack(alignment: .leading, spacing: 12) {
                        Text("プログラム詳細")
                            .font(.headline)
                        
                        Text(template.description)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                    
                    // Habits included
                    VStack(alignment: .leading, spacing: 12) {
                        Text("含まれる習慣 (\(template.habits.count)個)")
                            .font(.headline)
                        
                        VStack(spacing: 8) {
                            ForEach(template.habits, id: \.name) { habit in
                                HStack {
                                    Text(habit.emoji)
                                        .font(.system(size: 24))
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(habit.name)
                                            .font(.system(size: 15, weight: .medium))
                                        
                                        if let duration = habit.duration {
                                            Text("\(duration)分")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    
                                    Spacer()
                                }
                                .padding()
                                .background(Color(.secondarySystemGroupedBackground))
                                .cornerRadius(12)
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // Benefits
                    VStack(alignment: .leading, spacing: 12) {
                        Text("期待できる効果")
                            .font(.headline)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(template.benefits, id: \.self) { benefit in
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.progressGreen)
                                    Text(benefit)
                                        .font(.body)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // Tips
                    VStack(alignment: .leading, spacing: 12) {
                        Text("成功のポイント")
                            .font(.headline)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(template.tips, id: \.self) { tip in
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "lightbulb.fill")
                                        .foregroundColor(.yellow)
                                    Text(tip)
                                        .font(.body)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // Stats
                    HStack(spacing: 40) {
                        StatColumn(title: "人気", value: "\(template.popularity)", icon: "heart.fill", color: .red)
                        StatColumn(title: "評価", value: String(format: "%.1f", template.rating), icon: "star.fill", color: .yellow)
                        StatColumn(title: "レビュー", value: "\(template.reviewCount)", icon: "message.fill", color: .blue)
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(12)
                    .padding(.horizontal)
                    
                    // Tags
                    FlowLayout(spacing: 8) {
                        ForEach(template.tags, id: \.self) { tag in
                            Text(tag)
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.turquoise.opacity(0.2))
                                .foregroundColor(.turquoise)
                                .cornerRadius(16)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Start button
                    Button(action: { showStartConfirmation = true }) {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("このテンプレートを始める")
                        }
                        .foregroundColor(.white)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [.turquoise, .orange],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    .alert("テンプレートを開始しますか？", isPresented: $showStartConfirmation) {
                        Button("キャンセル", role: .cancel) { }
                        Button("開始") {
                            // Start the template
                            dismiss()
                        }
                    } message: {
                        Text("「\(template.name)」の\(template.habits.count)個の習慣が追加されます。")
                    }
                    
                    Spacer(minLength: 40)
                }
            }
            .navigationTitle("テンプレート詳細")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct AuthorSection: View {
    let author: TemplateAuthor
    
    var body: some View {
        HStack(spacing: 16) {
            // Avatar placeholder
            Circle()
                .fill(Color.turquoise.opacity(0.2))
                .frame(width: 60, height: 60)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.system(size: 30))
                        .foregroundColor(.turquoise)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(author.name)
                        .font(.headline)
                    
                    if author.verified {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.blue)
                            .font(.caption)
                    }
                }
                
                Text(author.title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                if let specialty = author.specialty {
                    Text(specialty)
                        .font(.caption)
                        .foregroundColor(.turquoise)
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

struct StatColumn: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(color)
            
            Text(value)
                .font(.headline)
            
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - ViewModel
class TemplateStoreViewModel: ObservableObject {
    @Published var templates: [HabitTemplate] = []
    @Published var featuredTemplates: [HabitTemplate] = []
    
    init() {
        loadTemplates()
    }
    
    func loadTemplates() {
        templates = TemplateLibrary.shared.templates
        featuredTemplates = TemplateLibrary.shared.getFeaturedTemplates()
    }
    
    func startTemplate(_ template: HabitTemplate) {
        // Implementation to start a template
        // This would create habits from the template
    }
}
