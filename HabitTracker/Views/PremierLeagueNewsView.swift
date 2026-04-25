import SwiftUI
import WebKit

// MARK: - WebView Wrapper
struct WebView: UIViewRepresentable {
    let url: URL
    @Binding var isLoading: Bool

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        let request = URLRequest(url: url)
        webView.load(request)
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        if uiView.url != url {
            let request = URLRequest(url: url)
            uiView.load(request)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    class Coordinator: NSObject, WKNavigationDelegate {
        let parent: WebView

        init(parent: WebView) {
            self.parent = parent
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            parent.isLoading = true
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.isLoading = false
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            parent.isLoading = false
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            parent.isLoading = false
        }
    }
}

// MARK: - Premier League News View
struct PremierLeagueNewsView: View {
    @Environment(\.dismiss) private var dismiss

    enum NewsSource: String, CaseIterable {
        case live = "ライブスコア"
        case official = "公式"
        case soccerKing = "Soccer-King"
        case bbc = "BBC Sport"

        var url: URL {
            switch self {
            case .live:
                return URL(string: "https://www.flashscore.co.jp/england/premier-league/")!
            case .official:
                return URL(string: "https://www.premierleague.com/")!
            case .soccerKing:
                return URL(string: "https://soccer-king.jp/")!
            case .bbc:
                return URL(string: "https://www.bbc.com/sport/football/premier-league")!
            }
        }

        var icon: String {
            switch self {
            case .live: return "livephoto.play"
            case .official: return "trophy.fill"
            case .soccerKing: return "newspaper.fill"
            case .bbc: return "globe"
            }
        }
    }

    @State private var selectedSource: NewsSource = .official
    @State private var isLoading = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemBackground).ignoresSafeArea()

                VStack(spacing: 0) {
                    Picker("情報源", selection: $selectedSource) {
                        ForEach(NewsSource.allCases, id: \.self) { source in
                            Label(source.rawValue, systemImage: source.icon).tag(source)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 8)

                    ZStack {
                        WebView(url: selectedSource.url, isLoading: $isLoading)
                            .ignoresSafeArea(edges: .bottom)

                        if isLoading {
                            VStack(spacing: 12) {
                                ProgressView()
                                    .scaleEffect(1.3)
                                    .progressViewStyle(CircularProgressViewStyle(tint: .green))
                                Text("読み込み中...")
                                    .font(.footnote)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Color(.systemBackground).opacity(0.85))
                            .ignoresSafeArea()
                        }
                    }
                }
            }
            .navigationTitle("プレミアリーグ情報")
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
