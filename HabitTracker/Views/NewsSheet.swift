import SwiftUI
import SafariServices

// MARK: - News Sheet
struct NewsSheet: View {
    @Binding var newsItems: [NewsItem]
    @Binding var isLoading: Bool
    @Environment(\.dismiss) private var dismiss
    @State private var showSafari = false
    @State private var selectedURL: URL?
    @State private var selectedCategory: String = "すべて"

    private let categories = ["すべて", "国内", "国際", "ビジネス", "テック", "スポーツ"]

    private var filteredItems: [NewsItem] {
        if selectedCategory == "すべて" { return newsItems }
        return newsItems.filter { $0.category == selectedCategory }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // Source selector
                        sourceSelector

                        // News list
                        if isLoading {
                            loadingView
                        } else if filteredItems.isEmpty {
                            emptyView
                        } else {
                            newsList
                        }

                        Spacer(minLength: 40)
                    }
                    .padding(.top, 16)
                }
            }
            .navigationTitle("ニュース")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button { refreshNews() } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.title3)
                    }
                    .disabled(isLoading)
                }
            }
            .onAppear {
                if newsItems.isEmpty {
                    refreshNews()
                }
            }
            .sheet(isPresented: $showSafari) {
                if let url = selectedURL {
                    SafariView(url: url)
                }
            }
        }
    }

    // MARK: - Source Selector
    private var sourceSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(categories, id: \.self) { cat in
                    let isSelected = selectedCategory == cat
                    Button {
                        withAnimation(.spring(response: 0.25)) {
                            selectedCategory = cat
                        }
                    } label: {
                        Text(cat)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(isSelected ? .white : .primary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(isSelected ? Color.turquoise : Color(.secondarySystemGroupedBackground))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            Text("ニュースを読み込み中...")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 200)
    }

    // MARK: - Empty View
    private var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "newspaper")
                .font(.system(size: 50))
                .foregroundColor(.gray.opacity(0.5))

            Text("ニュースがありません")
                .font(.headline)
                .foregroundColor(.secondary)

            Button("再読み込み") {
                refreshNews()
            }
            .buttonStyle(.borderedProminent)
            .tint(.turquoise)
        }
        .frame(maxWidth: .infinity, minHeight: 300)
    }

    // MARK: - News List
    private var newsList: some View {
        VStack(spacing: 12) {
            ForEach(filteredItems) { item in
                NewsCard(item: item) {
                    if let url = URL(string: item.link) {
                        selectedURL = url
                        showSafari = true
                    }
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private func refreshNews() {
        isLoading = true
        Task {
            do {
                newsItems = try await NewsService.shared.fetchNews()
            } catch {
                print("Failed to fetch news: \(error)")
            }
            isLoading = false
        }
    }
}

// MARK: - News Card
struct NewsCard: View {
    let item: NewsItem
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                // Thumbnail or Category Icon
                thumbnailOrIcon
                    .frame(width: 80, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                // Content
                VStack(alignment: .leading, spacing: 8) {
                    // Header
                    HStack {
                        Text(item.source)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.turquoise)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(
                                Capsule()
                                    .fill(Color.turquoise.opacity(0.12))
                            )

                        Spacer()

                        Text(item.formattedDate)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    // Title
                    Text(item.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    // Summary
                    if let summary = item.summary {
                        Text(summary)
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                            .lineSpacing(2)
                    }
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .shadow(color: .black.opacity(0.03), radius: 8, x: 0, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.turquoise.opacity(0.1), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var thumbnailOrIcon: some View {
        if let urlString = item.thumbnailURL, let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(.tertiarySystemGroupedBackground))
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                case .failure:
                    categoryIconFallback
                @unknown default:
                    categoryIconFallback
                }
            }
        } else {
            categoryIconFallback
        }
    }

    private var categoryIconFallback: some View {
        ZStack {
            Color(.tertiarySystemGroupedBackground)
            Image(systemName: categoryIcon)
                .font(.system(size: 28))
                .foregroundColor(.turquoise.opacity(0.7))
        }
    }

    private var categoryIcon: String {
        switch item.category {
        case "国内": return "house.fill"
        case "国際": return "globe"
        case "ビジネス": return "chart.line.uptrend.xyaxis"
        case "テック": return "cpu.fill"
        case "スポーツ": return "sportscourt.fill"
        default: return "newspaper.fill"
        }
    }
}

// MARK: - Safari View
#if os(iOS)
import SafariServices

struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let config = SFSafariViewController.Configuration()
        config.entersReaderIfAvailable = true
        return SFSafariViewController(url: url, configuration: config)
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
#else
struct SafariView: View {
    let url: URL
    var body: some View {
        Link(destination: url) {
            Text(url.absoluteString)
        }
    }
}
#endif
