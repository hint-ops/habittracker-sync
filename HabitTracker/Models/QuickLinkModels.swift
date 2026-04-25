import Foundation
import SwiftUI

// MARK: - Quick Link Model
struct QuickLink: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    let urlScheme: String?  // nil for in-app actions
}

// MARK: - News Item Model
struct NewsItem: Identifiable {
    let id = UUID()
    let title: String
    let source: String
    let link: String
    let publishedAt: Date
    let summary: String?
    let category: String  // 国内, 国際, ビジネス, テック, スポーツ など
    let thumbnailURL: String?

    var formattedDate: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.localizedString(for: publishedAt, relativeTo: Date())
    }
}

// MARK: - News Service
class NewsService {
    static let shared = NewsService()

    func fetchNews() async throws -> [NewsItem] {
        // Google News RSS (日本語) から取得を試みる
        let sources: [(url: String, category: String)] = [
            ("https://news.google.com/rss/topics/CAAqJggKIiBDQkFTRWdvSUwyMHZNRFZxYUdjU0FtcGhHZ0pLVUNnQVAB?hl=ja&gl=JP&ceid=JP:ja", "国内"),
            ("https://news.google.com/rss/topics/CAAqJggKIiBDQkFTRWdvSUwyMHZNRGx1YlY4U0FtcGhHZ0pLVUNnQVAB?hl=ja&gl=JP&ceid=JP:ja", "国際"),
            ("https://news.google.com/rss/topics/CAAqJggKIiBDQkFTRWdvSUwyMHZNRGx6TkRjU0FtcGhHZ0pLVUNnQVAB?hl=ja&gl=JP&ceid=JP:ja", "ビジネス"),
            ("https://news.google.com/rss/topics/CAAqJggKIiBDQkFTRWdvSUwyMHZNRGRqTVhZU0FtcGhHZ0pLVUNnQVAB?hl=ja&gl=JP&ceid=JP:ja", "テック"),
            ("https://news.google.com/rss/topics/CAAqJggKIiBDQkFTRWdvSUwyMHZNRFp1ZEdvU0FtcGhHZ0pLVUNnQVAB?hl=ja&gl=JP&ceid=JP:ja", "スポーツ"),
        ]

        var allItems: [NewsItem] = []

        await withTaskGroup(of: [NewsItem].self) { group in
            for source in sources {
                group.addTask {
                    (try? await self.fetchRSS(urlString: source.url, category: source.category)) ?? []
                }
            }
            for await items in group {
                allItems.append(contentsOf: items)
            }
        }

        if allItems.isEmpty {
            return Self.mockItems
        }

        return allItems.sorted { $0.publishedAt > $1.publishedAt }
    }

    private func fetchRSS(urlString: String, category: String) async throws -> [NewsItem] {
        guard let url = URL(string: urlString) else { return [] }
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let xmlString = String(data: data, encoding: .utf8) else { return [] }

        var items: [NewsItem] = []
        let entries = xmlString.components(separatedBy: "<item>").dropFirst()
        for entry in entries.prefix(5) {
            let title = extractTag("title", from: entry)
                .replacingOccurrences(of: "<![CDATA[", with: "")
                .replacingOccurrences(of: "]]>", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let link = extractTag("link", from: entry).trimmingCharacters(in: .whitespacesAndNewlines)
            let pubDate = extractTag("pubDate", from: entry)
            let source = extractTag("source", from: entry)
                .replacingOccurrences(of: "<![CDATA[", with: "")
                .replacingOccurrences(of: "]]>", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)

            guard !title.isEmpty, !link.isEmpty else { continue }

            let date = Self.parsePubDate(pubDate) ?? Date()
            let sourceName = source.isEmpty ? category : source

            let thumbnail = Self.extractThumbnail(from: entry)

            items.append(NewsItem(
                title: title,
                source: sourceName,
                link: link,
                publishedAt: date,
                summary: nil,
                category: category,
                thumbnailURL: thumbnail
            ))
        }
        return items
    }

    private func extractTag(_ tag: String, from xml: String) -> String {
        guard let start = xml.range(of: "<\(tag)"),
              let tagEnd = xml[start.upperBound...].range(of: ">"),
              let end = xml[tagEnd.upperBound...].range(of: "</\(tag)>") else { return "" }
        return String(xml[tagEnd.upperBound..<end.lowerBound])
    }

    private static func extractThumbnail(from xml: String) -> String? {
        // media:thumbnail
        if let urlStart = xml.range(of: "media:thumbnail"),
           let urlValue = xml[urlStart.upperBound...].range(of: "url=\""),
           let urlEnd = xml[urlValue.upperBound...].range(of: "\"") {
            return String(xml[urlValue.upperBound..<urlEnd.lowerBound])
        }
        // enclosure
        if let encStart = xml.range(of: "<enclosure "),
           let urlValue = xml[encStart.upperBound...].range(of: "url=\""),
           let urlEnd = xml[urlValue.upperBound...].range(of: "\"") {
            return String(xml[urlValue.upperBound..<urlEnd.lowerBound])
        }
        // media:content
        if let mcStart = xml.range(of: "media:content"),
           let urlValue = xml[mcStart.upperBound...].range(of: "url=\""),
           let urlEnd = xml[urlValue.upperBound...].range(of: "\"") {
            return String(xml[urlValue.upperBound..<urlEnd.lowerBound])
        }
        return nil
    }

    private static func parsePubDate(_ str: String) -> Date? {
        let fmts = ["EEE, dd MMM yyyy HH:mm:ss Z", "EEE, d MMM yyyy HH:mm:ss Z"]
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        for fmt in fmts {
            f.dateFormat = fmt
            if let d = f.date(from: str) { return d }
        }
        return nil
    }

    // モックデータ（取得失敗時のフォールバック）
    static let mockItems: [NewsItem] = [
        NewsItem(title: "日本の最新政策について", source: "NHK", link: "https://www3.nhk.or.jp/news/", publishedAt: Date().addingTimeInterval(-1800), summary: "政府は新たな経済政策を発表した。", category: "国内", thumbnailURL: nil),
        NewsItem(title: "東京の天気予報", source: "気象庁", link: "https://www.jma.go.jp", publishedAt: Date().addingTimeInterval(-3600), summary: "今日は晴れのち曇り。最高気温25度の予想。", category: "国内", thumbnailURL: nil),
        NewsItem(title: "国際情勢の最新動向", source: "Reuters Japan", link: "https://jp.reuters.com", publishedAt: Date().addingTimeInterval(-5400), summary: "世界各地で注目のニュースが相次ぐ。", category: "国際", thumbnailURL: nil),
        NewsItem(title: "円相場の動き", source: "日経", link: "https://www.nikkei.com", publishedAt: Date().addingTimeInterval(-7200), summary: "為替市場では円が小幅に動いた。", category: "ビジネス", thumbnailURL: nil),
        NewsItem(title: "株式市場の今日", source: "東洋経済", link: "https://toyokeizai.net", publishedAt: Date().addingTimeInterval(-9000), summary: "日経平均は前日比で上昇して取引を終えた。", category: "ビジネス", thumbnailURL: nil),
        NewsItem(title: "最新AI技術の動向", source: "TechCrunch Japan", link: "https://jp.techcrunch.com", publishedAt: Date().addingTimeInterval(-10800), summary: "大手テック企業が新たなAI機能を発表。", category: "テック", thumbnailURL: nil),
        NewsItem(title: "スマートフォン新製品情報", source: "ASCII", link: "https://ascii.jp", publishedAt: Date().addingTimeInterval(-12600), summary: "新しいスマートフォンが話題を集めている。", category: "テック", thumbnailURL: nil),
        NewsItem(title: "プロ野球の試合結果", source: "スポーツ報知", link: "https://hochi.news/sports", publishedAt: Date().addingTimeInterval(-14400), summary: "昨日の試合は延長戦の末サヨナラ勝ち。", category: "スポーツ", thumbnailURL: nil),
        NewsItem(title: "サッカー日本代表の最新情報", source: "Goal.com", link: "https://www.goal.com/jp", publishedAt: Date().addingTimeInterval(-18000), summary: "次の試合に向けて代表メンバーが練習を開始。", category: "スポーツ", thumbnailURL: nil),
        NewsItem(title: "国連での会議が開幕", source: "朝日新聞", link: "https://www.asahi.com", publishedAt: Date().addingTimeInterval(-21600), summary: "気候変動をテーマにした国際会議が始まった。", category: "国際", thumbnailURL: nil),
    ]
}


// MARK: - News API Response Models
struct NewsAPIResponse: Codable {
    let articles: [NewsArticle]
}

struct NewsArticle: Codable {
    let title: String
    let description: String?
    let url: String
    let source: NewsSource
    let publishedAt: Date
}

struct NewsSource: Codable {
    let name: String
}
