import SwiftUI
import SwiftData

struct AddEditMovieSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let record: MovieRecord?

    @State private var title = ""
    @State private var director = ""
    @State private var releaseYearText = ""
    @State private var selectedGenres: Set<MovieGenre> = []
    @State private var rating = 3
    @State private var review = ""
    @State private var watchedDate = Date()
    @State private var watchLocation = ""
    @State private var streamingService = ""
    @State private var isRewatch = false
    @State private var posterEmoji = "🎬"
    @State private var tags = ""

    private var isEditing: Bool { record != nil }

    init(record: MovieRecord? = nil) {
        self.record = record
        if let r = record {
            _title = State(initialValue: r.title)
            _director = State(initialValue: r.director ?? "")
            _releaseYearText = State(initialValue: r.releaseYear.map { String($0) } ?? "")
            _selectedGenres = State(initialValue: Set(r.genreEnums))
            _rating = State(initialValue: r.rating)
            _review = State(initialValue: r.review ?? "")
            _watchedDate = State(initialValue: r.watchedDate)
            _watchLocation = State(initialValue: r.watchLocation ?? "")
            _streamingService = State(initialValue: r.streamingService ?? "")
            _isRewatch = State(initialValue: r.isRewatch)
            _posterEmoji = State(initialValue: r.posterEmoji ?? "🎬")
            _tags = State(initialValue: r.tags.joined(separator: ", "))
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("映画情報") {
                    TextField("タイトル", text: $title)
                    TextField("監督", text: $director)
                    TextField("公開年", text: $releaseYearText)
                        .keyboardType(.numberPad)

                    HStack {
                        Text("絵文字")
                        Spacer()
                        Text(posterEmoji)
                            .font(.title)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        // Simple emoji picker via text field could be added
                    }
                }

                Section("ジャンル") {
                    MovieFlowLayout(spacing: 8) {
                        ForEach(MovieGenre.allCases, id: \.self) { genre in
                            GenreChip(genre: genre, isSelected: selectedGenres.contains(genre)) {
                                if selectedGenres.contains(genre) {
                                    selectedGenres.remove(genre)
                                } else {
                                    selectedGenres.insert(genre)
                                }
                            }
                        }
                    }
                }

                Section("評価") {
                    HStack {
                        ForEach(1...5, id: \.self) { i in
                            Button {
                                rating = i
                            } label: {
                                Image(systemName: i <= rating ? "star.fill" : "star")
                                    .font(.title2)
                                    .foregroundStyle(.yellow)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }

                Section("詳細") {
                    DatePicker("観た日", selection: $watchedDate, displayedComponents: .date)
                    Toggle("リピート鑑賞", isOn: $isRewatch)
                    TextField("観た場所 (映画館/自宅等)", text: $watchLocation)
                    TextField("配信サービス", text: $streamingService)
                }

                Section("感想") {
                    TextEditor(text: $review)
                        .frame(minHeight: 80)
                }

                Section("タグ (カンマ区切り)") {
                    TextField("カルト, 感動, 衝撃", text: $tags)
                }
            }
            .navigationTitle(isEditing ? "映画を編集" : "映画を記録")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        save()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func save() {
        let year = Int(releaseYearText)
        let genreStrings = Array(selectedGenres).map { $0.rawValue }
        let tagList = tags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }

        if let record = record {
            record.title = title
            record.director = director.isEmpty ? nil : director
            record.releaseYear = year
            record.genres = genreStrings
            record.rating = rating
            record.review = review.isEmpty ? nil : review
            record.watchedDate = watchedDate
            record.watchLocation = watchLocation.isEmpty ? nil : watchLocation
            record.streamingService = streamingService.isEmpty ? nil : streamingService
            record.isRewatch = isRewatch
            record.posterEmoji = posterEmoji
            record.tags = tagList
        } else {
            let newRecord = MovieRecord(
                title: title,
                director: director.isEmpty ? nil : director,
                releaseYear: year,
                genres: genreStrings,
                rating: rating,
                review: review.isEmpty ? nil : review,
                watchedDate: watchedDate,
                watchLocation: watchLocation.isEmpty ? nil : watchLocation,
                streamingService: streamingService.isEmpty ? nil : streamingService,
                isRewatch: isRewatch,
                tags: tagList,
                posterEmoji: posterEmoji
            )
            modelContext.insert(newRecord)
        }
        try? modelContext.save()
        dismiss()
    }
}

struct AddEditWatchlistSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let item: WatchlistItem?

    @State private var title = ""
    @State private var director = ""
    @State private var releaseYearText = ""
    @State private var selectedGenres: Set<MovieGenre> = []
    @State private var priority = 2
    @State private var note = ""
    @State private var recommendedReason = ""
    @State private var source = ""

    private var isEditing: Bool { item != nil }

    init(item: WatchlistItem? = nil) {
        self.item = item
        if let i = item {
            _title = State(initialValue: i.title)
            _director = State(initialValue: i.director ?? "")
            _releaseYearText = State(initialValue: i.releaseYear.map { String($0) } ?? "")
            _selectedGenres = State(initialValue: Set(i.genres.compactMap { MovieGenre(rawValue: $0) }))
            _priority = State(initialValue: i.priority)
            _note = State(initialValue: i.note ?? "")
            _recommendedReason = State(initialValue: i.recommendedReason ?? "")
            _source = State(initialValue: i.source ?? "")
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("映画情報") {
                    TextField("タイトル", text: $title)
                    TextField("監督", text: $director)
                    TextField("公開年", text: $releaseYearText)
                        .keyboardType(.numberPad)
                }

                Section("ジャンル") {
                    MovieFlowLayout(spacing: 8) {
                        ForEach(MovieGenre.allCases, id: \.self) { genre in
                            GenreChip(genre: genre, isSelected: selectedGenres.contains(genre)) {
                                if selectedGenres.contains(genre) {
                                    selectedGenres.remove(genre)
                                } else {
                                    selectedGenres.insert(genre)
                                }
                            }
                        }
                    }
                }

                Section("優先度") {
                    Picker("優先度", selection: $priority) {
                        Text("低").tag(1)
                        Text("中").tag(2)
                        Text("高").tag(3)
                    }
                    .pickerStyle(.segmented)
                }

                Section("メモ") {
                    TextEditor(text: $note)
                        .frame(minHeight: 60)
                }

                Section("推薦情報") {
                    TextField("おすすめ理由", text: $recommendedReason)
                    TextField("情報源", text: $source)
                }
            }
            .navigationTitle(isEditing ? "観たいリストを編集" : "観たい映画を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        save()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func save() {
        let year = Int(releaseYearText)
        let genreStrings = Array(selectedGenres).map { $0.rawValue }

        if let item = item {
            item.title = title
            item.director = director.isEmpty ? nil : director
            item.releaseYear = year
            item.genres = genreStrings
            item.priority = priority
            item.note = note.isEmpty ? nil : note
            item.recommendedReason = recommendedReason.isEmpty ? nil : recommendedReason
            item.source = source.isEmpty ? nil : source
        } else {
            let newItem = WatchlistItem(
                title: title,
                director: director.isEmpty ? nil : director,
                releaseYear: year,
                genres: genreStrings,
                priority: priority,
                note: note.isEmpty ? nil : note,
                recommendedReason: recommendedReason.isEmpty ? nil : recommendedReason,
                source: source.isEmpty ? nil : source
            )
            modelContext.insert(newItem)
        }
        try? modelContext.save()
        dismiss()
    }
}

struct GenreChip: View {
    let genre: MovieGenre
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 4) {
                Image(systemName: genre.icon)
                    .font(.caption2)
                Text(genre.rawValue)
                    .font(.system(size: 12, weight: .medium))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(isSelected ? genre.color.opacity(0.2) : Color(.tertiarySystemGroupedBackground))
            .foregroundStyle(isSelected ? genre.color : .secondary)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? genre.color.opacity(0.5) : Color.clear, lineWidth: 1)
            )
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}

struct MovieFlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, subviews: subviews, spacing: spacing)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: result.positions[index].x + bounds.minX, y: result.positions[index].y + bounds.minY), proposal: .unspecified)
        }
    }

    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var lineHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += lineHeight + spacing
                    lineHeight = 0
                }
                positions.append(CGPoint(x: x, y: y))
                lineHeight = max(lineHeight, size.height)
                x += size.width + spacing
            }
            self.size = CGSize(width: maxWidth, height: y + lineHeight)
        }
    }
}
