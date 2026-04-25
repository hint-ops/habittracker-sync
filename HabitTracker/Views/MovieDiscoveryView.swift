import SwiftUI
import SwiftData
import Charts

enum MovieTab: String, CaseIterable {
    case discovery = "発見"
    case watched = "記録"
    case analysis = "分析"

    var icon: String {
        switch self {
        case .discovery: return "sparkles"
        case .watched: return "film.fill"
        case .analysis: return "chart.pie.fill"
        }
    }
}

struct MovieDiscoveryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \MovieRecord.watchedDate, order: .reverse) private var records: [MovieRecord]
    @Query(sort: \WatchlistItem.priority, order: .reverse) private var watchlist: [WatchlistItem]

    @State private var selectedTab: MovieTab = .discovery
    @State private var showingAddSheet = false
    @State private var editingRecord: MovieRecord? = nil
    @State private var editingWatchlist: WatchlistItem? = nil
    @State private var searchText = ""
    @State private var selectedGenreFilter: MovieGenre? = nil

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                tabPicker

                ScrollView {
                    switch selectedTab {
                    case .discovery:
                        DiscoveryTab(records: records, watchlist: watchlist)
                    case .watched:
                        WatchedTab(records: filteredRecords, onEdit: { editingRecord = $0 }, onDelete: deleteRecord)
                    case .analysis:
                        AnalysisTab(records: records)
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("映画探求")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        if selectedTab == .watched {
                            showingAddSheet = true
                        } else {
                            selectedTab = .watched
                            showingAddSheet = true
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddEditMovieSheet()
        }
        .sheet(item: $editingRecord) { record in
            AddEditMovieSheet(record: record)
        }
        .sheet(item: $editingWatchlist) { item in
            AddEditWatchlistSheet(item: item)
        }
        .searchable(text: $searchText, placement: .navigationBarDrawer, prompt: "映画を検索")
    }

    private var tabPicker: some View {
        Picker("", selection: $selectedTab) {
            ForEach(MovieTab.allCases, id: \.self) { tab in
                Label(tab.rawValue, systemImage: tab.icon).tag(tab)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private var filteredRecords: [MovieRecord] {
        var result = records
        if !searchText.isEmpty {
            result = result.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
        }
        if let genre = selectedGenreFilter {
            result = result.filter { $0.genres.contains(genre.rawValue) }
        }
        return result
    }

    private func deleteRecord(_ record: MovieRecord) {
        modelContext.delete(record)
        try? modelContext.save()
    }
}

// MARK: - Discovery Tab
struct DiscoveryTab: View {
    let records: [MovieRecord]
    let watchlist: [WatchlistItem]
    @Environment(\.modelContext) private var modelContext
    @State private var showingAddWatchlist = false

    private var watchedTitles: Set<String> {
        Set(records.map { $0.title })
    }

    private var unwatchedCurated: [CuratedMovie] {
        CuratedMovie.allMovies.filter { !watchedTitles.contains($0.title) }
    }

    private var recommendations: [CuratedMovie] {
        let preferredGenres = Set(records.flatMap { $0.genreEnums })
        guard !preferredGenres.isEmpty else { return Array(unwatchedCurated.prefix(6)) }
        let scored = unwatchedCurated.map { movie -> (CuratedMovie, Int) in
            let match = movie.genres.filter { preferredGenres.contains($0) }.count
            return (movie, match)
        }
        return scored.sorted { $0.1 > $1.1 }.prefix(10).map { $0.0 }
    }

    var body: some View {
        VStack(spacing: 20) {
            // For You Section
            if !recommendations.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Label("あなたへのおすすめ", systemImage: "sparkles")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                    .padding(.horizontal, 20)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(recommendations) { movie in
                                CuratedMovieCard(movie: movie) {
                                    addToWatchlist(movie)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
            }

            // Watchlist
            if !watchlist.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Label("観たいリスト", systemImage: "bookmark.fill")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("\(watchlist.filter { !$0.isWatched }.count)件")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 20)

                    VStack(spacing: 8) {
                        ForEach(watchlist.filter { !$0.isWatched }.prefix(5)) { item in
                            WatchlistRow(item: item) {
                                markWatched(item)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }

            // All Discovery
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("映画カタログ", systemImage: "film")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(unwatchedCurated.count) 未鑑賞")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)

                LazyVStack(spacing: 10) {
                    ForEach(unwatchedCurated.prefix(20)) { movie in
                        CuratedMovieListRow(movie: movie) {
                            addToWatchlist(movie)
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.vertical, 12)
    }

    private func addToWatchlist(_ movie: CuratedMovie) {
        let item = WatchlistItem(
            title: movie.title,
            director: movie.director,
            releaseYear: movie.year,
            genres: movie.genres.map { $0.rawValue },
            priority: 2,
            recommendedReason: movie.description,
            source: "カタログ"
        )
        modelContext.insert(item)
        try? modelContext.save()
    }

    private func markWatched(_ item: WatchlistItem) {
        item.isWatched = true
        let record = MovieRecord(
            title: item.title,
            director: item.director,
            releaseYear: item.releaseYear,
            genres: item.genres,
            watchedDate: Date()
        )
        modelContext.insert(record)
        try? modelContext.save()
    }
}

struct CuratedMovieCard: View {
    let movie: CuratedMovie
    let onAdd: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        LinearGradient(
                            colors: [Color.purple.opacity(0.7), Color.indigo.opacity(0.5)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 160, height: 100)

                Text(movie.emoji)
                    .font(.system(size: 48))
            }

            Text(movie.title)
                .font(.system(size: 13, weight: .semibold))
                .lineLimit(2)
                .frame(width: 160, alignment: .leading)

            Text(movie.director)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            HStack(spacing: 4) {
                ForEach(movie.genres.prefix(2), id: \.self) { genre in
                    Text(genre.rawValue)
                        .font(.system(size: 9, weight: .medium))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(genre.color.opacity(0.15))
                        .foregroundStyle(genre.color)
                        .cornerRadius(4)
                }
            }

            Button(action: onAdd) {
                Label("観たい", systemImage: "plus")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(Color.indigo)
                    .cornerRadius(8)
            }
        }
        .frame(width: 160)
    }
}

struct CuratedMovieListRow: View {
    let movie: CuratedMovie
    let onAdd: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(movie.emoji)
                .font(.system(size: 32))
                .frame(width: 44, height: 44)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(10)

            VStack(alignment: .leading, spacing: 3) {
                Text(movie.title)
                    .font(.system(size: 15, weight: .semibold))
                Text("\(movie.director) · \(String(movie.year))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack(spacing: 4) {
                    ForEach(movie.genres.prefix(3), id: \.self) { genre in
                        Text(genre.rawValue)
                            .font(.system(size: 9))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(genre.color.opacity(0.12))
                            .foregroundStyle(genre.color)
                            .cornerRadius(4)
                    }
                }
            }

            Spacer()

            Button(action: onAdd) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(.indigo)
            }
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}

struct WatchlistRow: View {
    let item: WatchlistItem
    let onWatched: () -> Void

    var priorityColor: Color {
        switch item.priority {
        case 3: return .red
        case 2: return .orange
        default: return .gray
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(.system(size: 15, weight: .semibold))
                if let director = item.director {
                    Text(director)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                if let reason = item.recommendedReason {
                    Text(reason)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            HStack(spacing: 8) {
                Capsule()
                    .fill(priorityColor.opacity(0.2))
                    .frame(width: 8, height: 8)

                Button(action: onWatched) {
                    Text("観た")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.green)
                        .cornerRadius(8)
                }
            }
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}

// MARK: - Watched Tab
struct WatchedTab: View {
    let records: [MovieRecord]
    let onEdit: (MovieRecord) -> Void
    let onDelete: (MovieRecord) -> Void

    var body: some View {
        VStack(spacing: 12) {
            if records.isEmpty {
                EmptyMovieState(icon: "film", title: "まだ記録がありません", subtitle: "観た映画を登録してみよう")
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(records) { record in
                        WatchedMovieRow(record: record, onEdit: onEdit, onDelete: onDelete)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.vertical, 12)
    }
}

struct WatchedMovieRow: View {
    let record: MovieRecord
    let onEdit: (MovieRecord) -> Void
    let onDelete: (MovieRecord) -> Void
    @State private var showingDelete = false

    var body: some View {
        HStack(spacing: 12) {
            Text(record.posterEmoji ?? defaultEmoji)
                .font(.system(size: 36))
                .frame(width: 50, height: 50)
                .background(Color(.tertiarySystemGroupedBackground))
                .cornerRadius(10)

            VStack(alignment: .leading, spacing: 3) {
                Text(record.title)
                    .font(.system(size: 15, weight: .semibold))
                HStack(spacing: 4) {
                    if let director = record.director {
                        Text(director)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if let year = record.releaseYear {
                        Text("· \(String(year))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                HStack(spacing: 2) {
                    ForEach(0..<5) { i in
                        Image(systemName: i < record.rating ? "star.fill" : "star")
                            .font(.system(size: 10))
                            .foregroundStyle(i < record.rating ? .yellow : .gray.opacity(0.3))
                    }
                }
                if let review = record.review, !review.isEmpty {
                    Text(review)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            Button { onEdit(record) } label: {
                Image(systemName: "pencil.circle")
                    .font(.system(size: 18))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .contextMenu {
            Button { onEdit(record) } label: {
                Label("編集", systemImage: "pencil")
            }
            Button(role: .destructive) { onDelete(record) } label: {
                Label("削除", systemImage: "trash")
            }
        }
    }

    private var defaultEmoji: String {
        let genreEmoji: [MovieGenre: String] = [
            .action: "💥", .adventure: "🗺️", .animation: "🎨", .comedy: "😂",
            .crime: "🔪", .documentary: "📹", .drama: "🎭", .family: "👨‍👩‍👧‍👦",
            .fantasy: "🧙", .horror: "👻", .musical: "🎵", .mystery: "🔍",
            .romance: "💕", .scifi: "🚀", .thriller: "😰", .war: "⚔️",
            .western: "🤠", .indie: "🎬", .japanese: "🗾", .foreign: "🌍",
            .superhero: "🦸", .noir: "🌑", .psychological: "🧠", .sliceOfLife: "🏠"
        ]
        if let first = record.genreEnums.first, let emoji = genreEmoji[first] {
            return emoji
        }
        return "🎬"
    }
}

// MARK: - Analysis Tab
struct AnalysisTab: View {
    let records: [MovieRecord]

    private var genreCounts: [(MovieGenre, Int)] {
        var counts: [MovieGenre: Int] = [:]
        for record in records {
            for genre in record.genreEnums {
                counts[genre, default: 0] += 1
            }
        }
        return counts.sorted { $0.value > $1.value }
    }

    private var directorCounts: [(String, Int)] {
        var counts: [String: Int] = [:]
        for record in records {
            if let director = record.director, !director.isEmpty {
                counts[director, default: 0] += 1
            }
        }
        return counts.sorted { $0.value > $1.value }.prefix(8).map { ($0.key, $0.value) }
    }

    private var decadeCounts: [(String, Int)] {
        var counts: [String: Int] = [:]
        for record in records {
            if let year = record.releaseYear {
                let decade = "\(year / 10 * 10)s"
                counts[decade, default: 0] += 1
            }
        }
        return counts.sorted { $0.key < $1.key }
    }

    private var averageRating: Double {
        guard !records.isEmpty else { return 0 }
        return Double(records.reduce(0) { $0 + $1.rating }) / Double(records.count)
    }

    var body: some View {
        VStack(spacing: 20) {
            if records.isEmpty {
                EmptyMovieState(icon: "chart.pie", title: "分析するには記録が必要です", subtitle: "映画を観たら記録しましょう")
            } else {
                // Stats summary
                HStack(spacing: 12) {
                    StatTile(value: "\(records.count)", label: "観た映画", color: .indigo)
                    StatTile(value: String(format: "%.1f", averageRating), label: "平均評価", color: .yellow)
                    StatTile(value: "\(Set(records.compactMap { $0.director }).count)", label: "監督数", color: .purple)
                }
                .padding(.horizontal, 16)

                // Genre chart
                VStack(alignment: .leading, spacing: 12) {
                    Label("ジャンル分布", systemImage: "theatermasks.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.secondary)

                    if #available(iOS 17.0, *) {
                        Chart(genreCounts, id: \.0) { item in
                            SectorMark(
                                angle: .value("Count", item.1),
                                innerRadius: .ratio(0.5)
                            )
                            .foregroundStyle(by: .value("Genre", item.0.rawValue))
                        }
                        .frame(height: 200)
                        .chartLegend(position: .bottom, spacing: 8)
                    } else {
                        LazyVStack(spacing: 8) {
                            ForEach(genreCounts.prefix(8), id: \.0) { genre, count in
                                HStack {
                                    Label(genre.rawValue, systemImage: genre.icon)
                                        .font(.caption)
                                    Spacer()
                                    Text("\(count)")
                                        .font(.caption.bold())
                                    GeometryReader { geo in
                                        Capsule()
                                            .fill(genre.color.opacity(0.7))
                                            .frame(width: geo.size.width * CGFloat(count) / CGFloat(genreCounts.first?.1 ?? 1), height: 6)
                                    }
                                    .frame(width: 80, height: 6)
                                }
                            }
                        }
                    }
                }
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(16)
                .padding(.horizontal, 16)

                // Director ranking
                VStack(alignment: .leading, spacing: 12) {
                    Label("お気に入り監督", systemImage: "person.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.secondary)

                    VStack(spacing: 8) {
                        ForEach(directorCounts, id: \.0) { director, count in
                            HStack {
                                Text(director)
                                    .font(.system(size: 14))
                                Spacer()
                                Text("\(count)本")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(16)
                .padding(.horizontal, 16)

                // Decade distribution
                if !decadeCounts.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("年代分布", systemImage: "calendar")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.secondary)

                        if #available(iOS 17.0, *) {
                            Chart(decadeCounts, id: \.0) { item in
                                BarMark(
                                    x: .value("Decade", item.0),
                                    y: .value("Count", item.1)
                                )
                                .foregroundStyle(Color.indigo.gradient)
                            }
                            .frame(height: 160)
                        } else {
                            LazyVStack(spacing: 8) {
                                ForEach(decadeCounts, id: \.0) { decade, count in
                                    HStack {
                                        Text(decade)
                                            .font(.caption)
                                        Spacer()
                                        Text("\(count)")
                                            .font(.caption.bold())
                                        GeometryReader { geo in
                                            Capsule()
                                                .fill(Color.indigo.opacity(0.7))
                                                .frame(width: geo.size.width * CGFloat(count) / CGFloat(decadeCounts.map { $0.1 }.max() ?? 1), height: 6)
                                        }
                                        .frame(width: 80, height: 6)
                                    }
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(16)
                    .padding(.horizontal, 16)
                }

                // Taste insight
                TasteInsightCard(records: records, genreCounts: genreCounts)
                    .padding(.horizontal, 16)
            }
        }
        .padding(.vertical, 12)
    }
}

struct StatTile: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(color)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(14)
    }
}

struct TasteInsightCard: View {
    let records: [MovieRecord]
    let genreCounts: [(MovieGenre, Int)]

    private var topGenre: MovieGenre? { genreCounts.first?.0 }
    private var topEra: String? {
        var counts: [String: Int] = [:]
        for r in records {
            if let y = r.releaseYear {
                let era = y < 1980 ? "クラシック" : y < 2000 ? "80-90年代" : y < 2010 ? "2000年代" : "2010年代以降"
                counts[era, default: 0] += 1
            }
        }
        return counts.max { $0.value < $1.value }?.key
    }

    private var avgRatingStr: String {
        let avg = Double(records.reduce(0) { $0 + $1.rating }) / Double(records.count)
        return String(format: "%.1f", avg)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("あなたの映画タイプ", systemImage: "sparkles")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.secondary)

            Text(insightText)
                .font(.system(size: 15))
                .foregroundStyle(.primary)
                .lineLimit(nil)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [.indigo.opacity(0.15), .purple.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.indigo.opacity(0.2), lineWidth: 1)
        )
    }

    private var insightText: String {
        var parts: [String] = []
        if let genre = topGenre {
            parts.append("\(genre.rawValue)系")
        }
        if let era = topEra {
            parts.append("\(era)作品")
        }
        let genreStr = parts.isEmpty ? "様々な" : parts.joined(separator: "・")
        return "\(genreStr)を好む傾向があり、平均評価は\(avgRatingStr)点。\(records.count)本の記録から、あなたの映画の好みが浮かび上がっています。まだ観ていない名作もチェックしてみましょう！"
    }
}

// MARK: - Empty State
struct EmptyMovieState: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 16) {
            Spacer().frame(height: 40)
            Image(systemName: icon)
                .font(.system(size: 56))
                .foregroundStyle(.secondary.opacity(0.5))
            Text(title)
                .font(.headline)
                .foregroundStyle(.secondary)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary.opacity(0.7))
                .multilineTextAlignment(.center)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 40)
    }
}
