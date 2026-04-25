import SwiftUI

struct DiaryView: View {
    @StateObject private var viewModel = DiaryViewModel()
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showMoodChart = false
    @State private var showFilters = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Mood chart toggle
                Button(action: { showMoodChart.toggle() }) {
                    HStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(colors: [.purple.opacity(0.2), .pink.opacity(0.15)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                )
                                .frame(width: 32, height: 32)
                            Image(systemName: "chart.pie.fill")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(LinearGradient(colors: [.purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing))
                        }
                        Text("気分分布")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.primary)
                        Spacer()
                        Image(systemName: showMoodChart ? "chevron.up" : "chevron.down")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                
                if showMoodChart {
                    MoodChartView(moodDistribution: viewModel.moodDistribution)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 10)
                        .transition(.opacity)
                }
                
                // Search & Filter bar
                searchFilterBar
                
                // Date selector
                DateSelectorView(selectedDate: $viewModel.selectedDate)
                    .padding(.horizontal)
                    .padding(.bottom, 10)
                
                // Today's entry or add button
                if let entry = viewModel.entryForDate(viewModel.selectedDate) {
                    TodayEntryView(entry: entry, onEdit: {
                        viewModel.editEntry(entry)
                    }, onDelete: {
                        if let idx = viewModel.entries.firstIndex(where: { $0.id == entry.id }) {
                            viewModel.deleteEntry(at: IndexSet(integer: idx))
                        }
                    })
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)
                }
                
                // Entries list - grouped by month
                List {
                    if viewModel.groupedEntries.isEmpty {
                        Section {
                            VStack(spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [.purple.opacity(0.2), .pink.opacity(0.15)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 72, height: 72)
                                    Image(systemName: "book.closed")
                                        .font(.system(size: 30, weight: .medium))
                                        .foregroundStyle(
                                            LinearGradient(colors: [.purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing)
                                        )
                                }
                                Text("まだ日記がありません")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.primary)
                                Text("最初の日記を書いて、毎日の思い出を残しましょう")
                                    .font(.system(size: 13))
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 48)
                            .padding(.horizontal, 24)
                        }
                    } else {
                        ForEach(viewModel.groupedEntries, id: \.month) { group in
                            Section(header:
                        HStack(spacing: 6) {
                            Capsule()
                                .fill(Color.turquoise.opacity(0.4))
                                .frame(width: 4, height: 16)
                            Text(group.month)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.primary)
                            Spacer()
                        }
                        .padding(.horizontal, 4)
                        .textCase(nil)
                    ) {
                                ForEach(group.entries) { entry in
                                    DiaryEntryRowView(entry: entry)
                                        .contentShape(Rectangle())
                                        .onTapGesture {
                                            viewModel.editEntry(entry)
                                        }
                                }
                                .onDelete { offsets in
                                    // Map offsets within the section to actual indices in entries array
                                    let entriesInSection = group.entries
                                    for offset in offsets {
                                        let entry = entriesInSection[offset]
                                        if let idx = viewModel.entries.firstIndex(where: { $0.id == entry.id }) {
                                            viewModel.deleteEntry(at: IndexSet(integer: idx))
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .listStyle(PlainListStyle())
                
                // Add button
                Button(action: {
                    viewModel.selectedDate = Date()
                    viewModel.showAddSheet = true
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 18))
                        Text("新しい日記")
                            .font(.system(size: 16, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(colors: [.turquoise, Color(red: 0.2, green: 0.6, blue: 0.8)], startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(16)
                    .shadow(color: .turquoise.opacity(0.35), radius: 12, x: 0, y: 4)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .background(Color(.systemBackground))
            .navigationTitle("日記")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                    }
                }
            }
            .onAppear { viewModel.setup(context: modelContext) }
            .sheet(isPresented: $viewModel.showAddSheet, onDismiss: {
                viewModel.resetForm()
            }) {
                AddDiarySheet(viewModel: viewModel)
            }
        }
    }
    
    private var searchFilterBar: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("日記を検索", text: $viewModel.searchText)
                        .textFieldStyle(.plain)
                    if !viewModel.searchText.isEmpty {
                        Button { viewModel.searchText = "" } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(12)
                
                Button { showFilters.toggle() } label: {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                        .font(.title3)
                        .foregroundColor(viewModel.moodFilter != nil || viewModel.tagFilter != nil ? .turquoise : .secondary)
                }
            }
            .padding(.horizontal, 16)
            
            if showFilters {
                VStack(spacing: 10) {
                    // Mood filter chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            FilterChip(
                                label: "すべて",
                                isSelected: viewModel.moodFilter == nil,
                                color: .secondary
                            ) {
                                viewModel.moodFilter = nil
                            }
                            ForEach(Mood.allCases, id: \.self) { mood in
                                FilterChip(
                                    label: "\(mood.emoji) \(mood.displayName)",
                                    isSelected: viewModel.moodFilter == mood,
                                    color: mood.color
                                ) {
                                    viewModel.moodFilter = viewModel.moodFilter == mood ? nil : mood
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    
                    // Tag filter chips
                    if !viewModel.allTags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                FilterChip(
                                    label: "すべてのタグ",
                                    isSelected: viewModel.tagFilter == nil,
                                    color: .secondary
                                ) {
                                    viewModel.tagFilter = nil
                                }
                                ForEach(viewModel.allTags, id: \.self) { tag in
                                    FilterChip(
                                        label: "#\(tag)",
                                        isSelected: viewModel.tagFilter == tag,
                                        color: .turquoise
                                    ) {
                                        viewModel.tagFilter = viewModel.tagFilter == tag ? nil : tag
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                }
                .padding(.vertical, 4)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.bottom, 10)
    }
}

struct FilterChip: View {
    let label: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(isSelected ? .white : color)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? color : color.opacity(0.12))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct MoodChartView: View {
    let moodDistribution: [Mood: Int]
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 10) {
            ForEach(Mood.allCases, id: \.self) { mood in
                if let count = moodDistribution[mood], count > 0 {
                    VStack(spacing: 4) {
                        Text(mood.emoji)
                            .font(.system(size: 22))
                        Text("\(count)")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(mood.color)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(mood.color.opacity(colorScheme == .dark ? 0.12 : 0.08))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(mood.color.opacity(colorScheme == .dark ? 0.25 : 0.18), lineWidth: 0.5)
                            )
                    )
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .strokeBorder(Color.secondary.opacity(0.08), lineWidth: 0.5)
                )
        )
        .shadow(color: .black.opacity(0.04), radius: 10, x: 0, y: 4)
    }
}

struct TodayEntryView: View {
    let entry: DiaryEntry
    let onEdit: () -> Void
    let onDelete: () -> Void
    @Environment(\.colorScheme) private var colorScheme

    private var moodGradient: LinearGradient {
        let base = entry.mood.color
        return LinearGradient(
            colors: colorScheme == .dark
                ? [base.opacity(0.25), base.opacity(0.05)]
                : [base.opacity(0.18), base.opacity(0.04)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header strip
            HStack(spacing: 10) {
                HStack(spacing: 4) {
                    Text(entry.mood.emoji)
                        .font(.system(size: 20))
                    Text(entry.mood.displayName)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(entry.mood.color)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(entry.mood.color.opacity(colorScheme == .dark ? 0.15 : 0.1))
                .clipShape(Capsule())

                Spacer()

                if let weather = entry.weather {
                    Text(weather.emoji)
                        .font(.system(size: 18))
                }

                Menu {
                    Button(action: onEdit) {
                        Label("編集", systemImage: "pencil")
                    }
                    Button(role: .destructive, action: onDelete) {
                        Label("削除", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.secondary.opacity(0.6))
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 10)

            // Content
            Text(entry.content)
                .font(.system(size: 15, design: .serif))
                .lineLimit(4)
                .foregroundColor(.primary)
                .padding(.horizontal, 16)
                .padding(.bottom, 12)

            // Stamps preview
            if !entry.stamps.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 4) {
                        ForEach(entry.stamps.prefix(8), id: \.id) { stamp in
                            Text(stamp.emoji)
                                .font(.system(size: 22))
                                .rotationEffect(.degrees(Double.random(in: -15...15)))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)
                }
            }

            // Tags
            if !entry.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(entry.tags, id: \.self) { tag in
                            Text("#\(tag)")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.secondary.opacity(colorScheme == .dark ? 0.15 : 0.08))
                                .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 14)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(moodGradient)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .strokeBorder(entry.mood.color.opacity(colorScheme == .dark ? 0.2 : 0.15), lineWidth: 1)
                )
                .shadow(color: entry.mood.color.opacity(colorScheme == .dark ? 0.1 : 0.08), radius: 12, x: 0, y: 4)
        )
    }
}

struct DiaryEntryRowView: View {
    let entry: DiaryEntry
    @Environment(\.colorScheme) private var colorScheme

    private var moodAccent: Color { entry.mood.color }

    var body: some View {
        HStack(spacing: 0) {
            // Mood accent strip
            RoundedRectangle(cornerRadius: 3)
                .fill(moodAccent)
                .frame(width: 4)
                .padding(.vertical, 12)
                .padding(.leading, 10)
                .padding(.trailing, 4)

            // Date badge
            VStack(spacing: 2) {
                Text(dayOfWeek)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(moodAccent.opacity(0.8))
                Text(dayNumber)
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(.primary)
            }
            .frame(width: 42)

            // Mood & weather
            VStack(spacing: 2) {
                Text(entry.mood.emoji)
                    .font(.system(size: 22))
                if let weather = entry.weather {
                    Text(weather.emoji)
                        .font(.system(size: 12))
                }
            }
            .frame(width: 32)

            // Content
            VStack(alignment: .leading, spacing: 6) {
                Text(entry.content)
                    .font(.system(size: 14))
                    .foregroundColor(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                HStack(spacing: 6) {
                    if !entry.tags.isEmpty {
                        HStack(spacing: 4) {
                            ForEach(entry.tags.prefix(3), id: \.self) { tag in
                                Text("#\(tag)")
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundColor(moodAccent.opacity(0.85))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(moodAccent.opacity(colorScheme == .dark ? 0.12 : 0.08))
                                    .clipShape(Capsule())
                            }
                        }
                    }

                    if !entry.stamps.isEmpty {
                        HStack(spacing: 2) {
                            ForEach(entry.stamps.prefix(3), id: \.id) { stamp in
                                Text(stamp.emoji)
                                    .font(.system(size: 12))
                            }
                        }
                    }

                    Spacer()
                }
            }
            .padding(.trailing, 12)

            Spacer(minLength: 0)
        }
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(moodAccent.opacity(colorScheme == .dark ? 0.12 : 0.08), lineWidth: 0.5)
                )
        )
        .padding(.vertical, 2)
    }

    private var dayOfWeek: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "E"
        return formatter.string(from: entry.date)
    }

    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: entry.date)
    }
}

struct AddDiarySheet: View {
    @ObservedObject var viewModel: DiaryViewModel
    @State private var showAISuggestions = false
    @State private var aiSuggestions: [String] = []
    @State private var isGenerating = false
    @FocusState private var editorFocused: Bool
    @Environment(\.colorScheme) var colorScheme

    private let lineColor = Color(red: 0.8, green: 0.88, blue: 0.98).opacity(0.6)

    var body: some View {
        NavigationStack {
            ZStack {
                paperBackground
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        paperHeader.padding(.horizontal, 20).padding(.top, 12)
                        moodWeatherRow.padding(.horizontal, 20).padding(.top, 14)
                        Divider().background(Color.gray.opacity(0.3)).padding(.horizontal, 20).padding(.vertical, 10)
                        paperEditor.padding(.horizontal, 20)
                        if showAISuggestions {
                            aiPanel.padding(.horizontal, 16).padding(.top, 12)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                        if !viewModel.selectedStamps.isEmpty {
                            stampRow.padding(.horizontal, 20).padding(.top, 8)
                        }
                        tagField.padding(.horizontal, 20).padding(.top, 12)
                        Spacer(minLength: 60)
                    }
                }
            }
            .navigationTitle(viewModel.editingEntry != nil ? "日記を編集" : "今日の日記")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { viewModel.resetForm() }
                }
                ToolbarItemGroup(placement: .confirmationAction) {
                    Button {
                        withAnimation(.spring(response: 0.35)) {
                            showAISuggestions.toggle()
                            if showAISuggestions && aiSuggestions.isEmpty { generateSuggestions() }
                        }
                    } label: {
                        Image(systemName: showAISuggestions ? "sparkles.rectangle.stack.fill" : "sparkles")
                            .foregroundColor(.purple)
                    }
                    Button("保存") { viewModel.addEntry() }
                        .fontWeight(.bold).disabled(viewModel.diaryContent.isEmpty)
                }
            }
            .sheet(isPresented: $viewModel.showStampPicker) { StampPickerSheet(viewModel: viewModel) }
            .sheet(isPresented: $viewModel.showTemplatePicker) { TemplatePickerSheet(viewModel: viewModel) }
        }
    }

    // 紙テクスチャ背景
    private var paperBackground: some View {
        ZStack {
            (colorScheme == .dark ? Color(white: 0.15) : Color(red: 0.98, green: 0.97, blue: 0.93)).ignoresSafeArea()
            GeometryReader { geo in
                let count = Int(geo.size.height / 28) + 1
                VStack(spacing: 0) {
                    ForEach(0..<count, id: \.self) { _ in
                        Spacer()
                        (colorScheme == .dark ? Color(white: 0.3) : lineColor).frame(height: 0.5)
                    }
                }.padding(.top, 27)
            }.ignoresSafeArea()
            HStack {
                (colorScheme == .dark ? Color.red.opacity(0.3) : Color(red: 0.95, green: 0.65, blue: 0.65).opacity(0.5))
                    .frame(width: 1).padding(.leading, 52)
                Spacer()
            }.ignoresSafeArea()
        }
    }

    // ヘッダー
    private var paperHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(formattedDate)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(colorScheme == .dark ? .gray : Color(red: 0.5, green: 0.4, blue: 0.3))
                Text("Daily Journal")
                    .font(.system(size: 20, weight: .bold, design: .serif))
                    .foregroundColor(colorScheme == .dark ? .white : Color(red: 0.2, green: 0.15, blue: 0.1))
            }
            Spacer()
            HStack(spacing: 14) {
                Button { viewModel.showTemplatePicker = true } label: {
                    Image(systemName: "doc.text").foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.3))
                }
                Button { viewModel.showStampPicker = true } label: {
                    Image(systemName: "face.smiling").foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.3))
                }
            }
        }
    }

    // 気分・天気
    private var moodWeatherRow: some View {
        HStack {
            HStack(spacing: 4) {
                Text("気分").font(.system(size: 11)).foregroundColor(colorScheme == .dark ? .gray : Color(red: 0.5, green: 0.4, blue: 0.3))
                ForEach(Mood.allCases, id: \.self) { m in
                    Button { viewModel.selectedMood = m } label: {
                        Text(m.emoji)
                            .font(.system(size: viewModel.selectedMood == m ? 24 : 18))
                            .opacity(viewModel.selectedMood == m ? 1 : 0.4)
                    }.buttonStyle(.plain)
                }
            }
            Spacer()
            HStack(spacing: 4) {
                ForEach(WeatherType.allCases, id: \.self) { w in
                    Button { viewModel.selectedWeather = (viewModel.selectedWeather == w ? nil : w) } label: {
                        Text(w.emoji)
                            .font(.system(size: viewModel.selectedWeather == w ? 22 : 16))
                            .opacity(viewModel.selectedWeather == w ? 1 : 0.35)
                    }.buttonStyle(.plain)
                }
            }
        }
    }

    // 本文エディタ
    private var paperEditor: some View {
        ZStack(alignment: .topLeading) {
            if viewModel.diaryContent.isEmpty {
                Text("今日の出来事や気持ちを自由に書きましょう…")
                    .font(.system(size: 16, design: .serif))
                    .foregroundColor(colorScheme == .dark ? Color.gray : Color(red: 0.6, green: 0.55, blue: 0.45).opacity(0.7))
                    .padding(.top, 8).padding(.leading, 4)
            }
            TextEditor(text: $viewModel.diaryContent)
                .font(.system(size: 16, design: .serif))
                .foregroundColor(colorScheme == .dark ? .white : Color(red: 0.15, green: 0.12, blue: 0.08))
                .scrollContentBackground(.hidden).background(Color.clear)
                .frame(minHeight: 220).focused($editorFocused).lineSpacing(8)
        }
    }

    // AIサポートパネル
    private var aiPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("AIライティングサポート", systemImage: "sparkles")
                    .font(.system(size: 13, weight: .bold)).foregroundColor(.purple)
                Spacer()
                if isGenerating { ProgressView().scaleEffect(0.8) }
                else { Button { generateSuggestions() } label: {
                    Image(systemName: "arrow.clockwise").foregroundColor(.purple) }
                }
            }
            ForEach(aiSuggestions.indices, id: \.self) { i in
                Button { appendSuggestion(aiSuggestions[i]) } label: {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "plus.circle.fill").font(.system(size: 13)).foregroundColor(.purple)
                        Text(aiSuggestions[i]).font(.system(size: 13, design: .serif))
                            .foregroundColor(.primary).multilineTextAlignment(.leading)
                        Spacer()
                    }
                }.buttonStyle(.plain).padding(10)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.purple.opacity(colorScheme == .dark ? 0.2 : 0.06)))
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14)
            .fill(colorScheme == .dark ? Color(white: 0.2) : Color(red: 0.96, green: 0.94, blue: 1.0))
            .shadow(color: colorScheme == .dark ? .clear : .purple.opacity(0.1), radius: 8, y: 2))
    }

    private var stampRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(viewModel.selectedStamps.indices, id: \.self) { i in
                    Text(viewModel.selectedStamps[i].emoji).font(.system(size: 28))
                        .onTapGesture { viewModel.removeStamp(at: i) }
                }
            }
        }
    }

    private var tagField: some View {
        HStack(spacing: 6) {
            Image(systemName: "tag").font(.system(size: 12))
                .foregroundColor(colorScheme == .dark ? .gray : Color(red: 0.5, green: 0.4, blue: 0.3))
            TextField("タグ（カンマ区切り）", text: $viewModel.diaryTags)
                .font(.system(size: 13)).foregroundColor(colorScheme == .dark ? .white : Color(red: 0.4, green: 0.35, blue: 0.25))
        }
        .padding(.vertical, 6).padding(.horizontal, 10)
        .background(RoundedRectangle(cornerRadius: 8).stroke(colorScheme == .dark ? Color(white: 0.3) : lineColor, lineWidth: 1))
    }

    private func generateSuggestions() {
        isGenerating = true; aiSuggestions = []
        let content = viewModel.diaryContent.trimmingCharacters(in: .whitespacesAndNewlines)
        let mood = viewModel.selectedMood
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            let empty = content.isEmpty
            let moodStarters: [Mood: [String]] = [
                .amazing: ["今日は最高の一日だった。特に", "心から嬉しかったのは", "すごく充実していて、"],
                .good:    ["今日は良い一日だった。", "うまくいったことは", "気持ちよく過ごせた理由は"],
                .neutral: ["今日は普通の一日だったけど、", "ふと気づいたことがある。", "静かな一日の中で感じたのは"],
                .bad:     ["今日は少し辛かった。", "うまくいかなかったことがあって、", "正直しんどかったけど、"],
                .terrible: ["今日はとても大変だった。", "心が重い日だった。でも、", "辛い中でも一つだけ良かったのは"],
            ]
            aiSuggestions = Array((empty ? (moodStarters[mood] ?? ["今日は", "最近感じていることは"]) :
                ["そのとき感じた気持ちをもっと書くと…", "振り返ってみると、", "明日の自分へ伝えたいことは、",
                 "この経験から学んだことは、"]).prefix(3))
            self.isGenerating = false
        }
    }

    private func appendSuggestion(_ text: String) {
        if viewModel.diaryContent.isEmpty { viewModel.diaryContent = text }
        else {
            if viewModel.diaryContent.last != "\n" { viewModel.diaryContent += "\n" }
            viewModel.diaryContent += text
        }
        withAnimation { showAISuggestions = false }
    }

    private var formattedDate: String {
        let f = DateFormatter(); f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "yyyy年M月d日 (EEEE)"; return f.string(from: viewModel.effectiveDate)
    }
}





struct StampPickerSheet: View {
    @ObservedObject var viewModel: DiaryViewModel
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("スタンプを選んで日記を彩りましょう")
                    .font(.headline)
                    .padding(.top)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 16) {
                    ForEach(StampCollection.allStamps, id: \.self) { stamp in
                        Button(action: {
                            let randomX = Double.random(in: 0.1...0.9)
                            let randomY = Double.random(in: 0.1...0.9)
                            viewModel.addStamp(stamp, x: randomX, y: randomY)
                            dismiss()
                        }) {
                            Text(stamp)
                                .font(.system(size: 32))
                                .frame(width: 50, height: 50)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                }
                .padding()

                Spacer()
            }
            .navigationTitle("スタンプ")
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

// MARK: - Template Picker Sheet
struct TemplatePickerSheet: View {
    @ObservedObject var viewModel: DiaryViewModel
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("テンプレートを選んで日記を始めましょう")
                    .font(.headline)
                    .padding(.top)
                    .multilineTextAlignment(.center)

                VStack(spacing: 12) {
                    ForEach(DiaryTemplate.allCases, id: \.self) { template in
                        Button(action: {
                            viewModel.insertTemplate(template)
                            dismiss()
                        }) {
                            HStack(spacing: 16) {
                                Text(template.emoji)
                                    .font(.system(size: 40))

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(template.rawValue)
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundColor(.primary)

                                    Text(templatePreview(for: template))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .lineLimit(2)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                            }
                            .padding(16)
                            .background(Color(.secondarySystemGroupedBackground))
                            .cornerRadius(12)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)

                Spacer()
            }
            .navigationTitle("テンプレート")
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

    private func templatePreview(for template: DiaryTemplate) -> String {
        switch template {
        case .threeLines:
            return "朝の気分、ハイライト、振り返りの3行"
        case .gratitude:
            return "今日感謝したこと3つを記録"
        case .learning:
            return "学び、発見、次のアクション"
        }
    }
}
