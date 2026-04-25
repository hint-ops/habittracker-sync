import SwiftUI

// MARK: - Workout Music Hub
/// YouTube Music / Apple Music / Spotify のプレイリストへクイックアクセス。
/// ユーザーのお気に入りリンクも保存できる。
struct WorkoutMusicView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("custom_music_links") private var customLinksData: Data = Data()
    @State private var customLinks: [MusicLink] = []
    @State private var showAddSheet = false
    @State private var newTitle: String = ""
    @State private var newURL: String = ""
    @State private var showPasteSheet = false
    @State private var pasteError: String? = nil
    @State private var pasteSuccess = false
    @State private var editLink: MusicLink? = nil
    @State private var editTitle: String = ""

    struct MusicLink: Codable, Identifiable, Hashable {
        let id: UUID
        var title: String
        var url: String
        init(id: UUID = UUID(), title: String, url: String) {
            self.id = id; self.title = title; self.url = url
        }
    }

    // Curated workout playlists/apps
    private let presets: [(title: String, subtitle: String, icon: String, color: Color, url: String)] = [
        ("YouTube Music - ワークアウトMix", "HIIT・ランニング向け", "play.rectangle.fill", .red,
         "https://music.youtube.com/search?q=workout+hype"),
        ("YouTube - Workout Playlists", "カテゴリ別のプレイリスト", "play.circle.fill", .red,
         "https://www.youtube.com/results?search_query=best+workout+playlist+2024"),
        ("Apple Music - ワークアウト", "Apple純正のフィットネスキュレーション", "applelogo", .pink,
         "https://music.apple.com/browse/workout"),
        ("Spotify - Workout", "人気のフィットネスプレイリスト", "music.note", .green,
         "https://open.spotify.com/search/workout/playlists"),
        ("Amazon Music - Workout", "", "a.square.fill", .blue,
         "https://music.amazon.com/search/workout"),
    ]

    var body: some View {
        NavigationStack {
            List {
                Section("おすすめプレイリスト") {
                    ForEach(presets, id: \.title) { p in
                        Button { open(p.url) } label: {
                            HStack(spacing: 14) {
                                Image(systemName: p.icon)
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(width: 42, height: 42)
                                    .background(
                                        LinearGradient(colors: [p.color, p.color.opacity(0.7)],
                                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                                    )
                                    .cornerRadius(11)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(p.title)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(.primary)
                                    if !p.subtitle.isEmpty {
                                        Text(p.subtitle)
                                            .font(.system(size: 11))
                                            .foregroundColor(.secondary)
                                    }
                                }
                                Spacer()
                                Image(systemName: "arrow.up.right.square")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }

                // YouTube Music Quick Add Section
                Section {
                    Button { checkAndAddFromClipboard() } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "doc.on.clipboard")
                                .font(.system(size: 18))
                                .foregroundColor(.red)
                                .frame(width: 32, height: 32)
                                .background(Color.red.opacity(0.15))
                                .cornerRadius(8)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("YouTube Musicから追加")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.primary)
                                Text("クリップボードのURLを自動検出")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.red)
                        }
                    }

                    if pasteSuccess {
                        Label("追加しました！", systemImage: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.system(size: 13))
                    }
                    if let error = pasteError {
                        Text(error)
                            .font(.system(size: 12))
                            .foregroundColor(.red)
                    }
                } header: {
                    Text("YouTube Music")
                } footer: {
                    Text("YouTube Musicアプリでプレイリストを「共有」→「コピー」して、ここで追加できます。")
                }

                Section {
                    ForEach(customLinks) { link in
                        Button { open(link.url) } label: {
                            HStack {
                                Image(systemName: iconForURL(link.url)).foregroundColor(colorForURL(link.url))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(link.title).font(.system(size: 15, weight: .semibold)).foregroundColor(.primary)
                                    Text(link.url).font(.system(size: 10)).foregroundColor(.secondary).lineLimit(1)
                                }
                                Spacer()
                                Image(systemName: "arrow.up.right.square").foregroundColor(.secondary)
                            }
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                if let idx = customLinks.firstIndex(where: { $0.id == link.id }) {
                                    customLinks.remove(at: idx)
                                    save()
                                }
                            } label: {
                                Label("削除", systemImage: "trash")
                            }
                            Button {
                                editLink = link
                                editTitle = link.title
                            } label: {
                                Label("名前変更", systemImage: "pencil")
                            }
                            .tint(.orange)
                        }
                    }
                    .onDelete { offsets in
                        customLinks.remove(atOffsets: offsets)
                        save()
                    }
                    Button {
                        showAddSheet = true
                    } label: {
                        Label("リンクを追加", systemImage: "plus.circle.fill")
                    }
                } header: {
                    Text("マイプレイリスト (\(customLinks.count)件)")
                } footer: {
                    Text("YouTube/Spotify/SoundCloud などのプレイリストURLを保存して、ワークアウト中にすぐ開けます。")
                }
            }
            .navigationTitle("ワークアウトミュージック")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("閉じる") { dismiss() } }
            }
            .sheet(isPresented: $showAddSheet) {
                NavigationStack {
                    Form {
                        Section("プレイリスト") {
                            TextField("タイトル (例: ランニングMix)", text: $newTitle)
                            TextField("URL (https://...)", text: $newURL)
                                .keyboardType(.URL)
                                .autocapitalization(.none)
                        }
                    }
                    .navigationTitle("リンク追加")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("キャンセル") { showAddSheet = false; clear() }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("保存") {
                                guard !newTitle.isEmpty, !newURL.isEmpty else { return }
                                customLinks.append(MusicLink(title: newTitle, url: newURL))
                                save()
                                showAddSheet = false
                                clear()
                            }
                            .disabled(newTitle.isEmpty || newURL.isEmpty)
                        }
                    }
                }
            }
            .sheet(item: $editLink) { link in
                NavigationStack {
                    Form {
                        Section("プレイリスト名") {
                            TextField("タイトル", text: $editTitle)
                        }
                    }
                    .navigationTitle("名前変更")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("キャンセル") { editLink = nil; editTitle = "" }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("保存") {
                                if let idx = customLinks.firstIndex(where: { $0.id == link.id }) {
                                    customLinks[idx] = MusicLink(id: link.id, title: editTitle, url: link.url)
                                    save()
                                }
                                editLink = nil
                                editTitle = ""
                            }
                            .disabled(editTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
                }
            }
            .onAppear { load() }
        }
    }

    private func open(_ urlString: String) {
        guard let url = URL(string: urlString) else { return }
        UIApplication.shared.open(url)
    }

    private func load() {
        guard !customLinksData.isEmpty else { return }
        customLinks = (try? JSONDecoder().decode([MusicLink].self, from: customLinksData)) ?? []
    }

    private func save() {
        if let data = try? JSONEncoder().encode(customLinks) {
            customLinksData = data
        }
    }

    private func clear() {
        newTitle = ""
        newURL = ""
    }

    // MARK: - YouTube Music URL Detection
    private func checkAndAddFromClipboard() {
        pasteError = nil
        pasteSuccess = false

        guard let pasted = UIPasteboard.general.string else {
            pasteError = "クリップボードにURLがありません"
            return
        }

        // Detect YouTube Music or regular YouTube playlist URLs
        let detected = detectYouTubeMusicURL(from: pasted)
        guard let url = detected.url else {
            pasteError = "YouTube MusicのURLを検出できませんでした"
            return
        }

        // Check for duplicates
        if customLinks.contains(where: { $0.url == url }) {
            pasteError = "このURLは既に追加されています"
            return
        }

        // Extract title from URL if possible
        let title = detected.title ?? extractTitleFromURL(url) ?? "YouTube Music プレイリスト"

        // Add the link
        customLinks.append(MusicLink(title: title, url: url))
        save()
        pasteSuccess = true

        // Clear success message after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            pasteSuccess = false
        }
    }

    private func detectYouTubeMusicURL(from text: String) -> (url: String?, title: String?) {
        // YouTube Music patterns
        let patterns = [
            "music.youtube.com/playlist",
            "music.youtube.com/watch",
            "youtube.com/playlist",
            "youtube.com/watch",
            "youtu.be/"
        ]

        // Find URL in text (handling shared text that might contain extra content)
        let components = text.components(separatedBy: .whitespacesAndNewlines)
        for component in components {
            let trimmed = component.trimmingCharacters(in: .punctuationCharacters)
            for pattern in patterns {
                if trimmed.contains(pattern) {
                    // Ensure https prefix
                    var url = trimmed
                    if !url.hasPrefix("http") {
                        url = "https://" + url
                    }
                    return (url, nil)
                }
            }
        }

        // Check if entire text is a URL
        for pattern in patterns {
            if text.contains(pattern) {
                var url = text.trimmingCharacters(in: .whitespacesAndNewlines)
                if !url.hasPrefix("http") {
                    url = "https://" + url
                }
                return (url, nil)
            }
        }

        return (nil, nil)
    }

    private func extractTitleFromURL(_ urlString: String) -> String? {
        // Try to extract playlist name or video title from URL parameters
        guard let url = URL(string: urlString),
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return nil
        }

        // Check for playlist title in query params
        if let queryItems = components.queryItems {
            for item in queryItems {
                if item.name == "list" {
                    return "YouTube プレイリスト"
                }
            }
        }

        return nil
    }

    private func iconForURL(_ url: String) -> String {
        if url.contains("music.youtube.com") || url.contains("youtube.com") || url.contains("youtu.be") {
            return "play.rectangle.fill"
        } else if url.contains("spotify.com") {
            return "music.note"
        } else if url.contains("apple.com") {
            return "applelogo"
        } else if url.contains("amazon.com") {
            return "a.square.fill"
        }
        return "bookmark.fill"
    }

    private func colorForURL(_ url: String) -> Color {
        if url.contains("music.youtube.com") || url.contains("youtube.com") || url.contains("youtu.be") {
            return .red
        } else if url.contains("spotify.com") {
            return .green
        } else if url.contains("apple.com") {
            return .pink
        } else if url.contains("amazon.com") {
            return .blue
        }
        return .orange
    }
}
