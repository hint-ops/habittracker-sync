import Foundation
import NaturalLanguage

// MARK: - On-Device AI Service
/// オンデバイスAI機能を提供するサービス（プライバシー重視）

class OnDeviceAIService {
    static let shared = OnDeviceAIService()

    private init() {}

    /// テキストの感情分析を行う
    func analyzeSentiment(for text: String) -> SentimentResult {
        let tagger = NLTagger(tagSchemes: [.sentimentScore])
        tagger.string = text

        let (sentiment, _) = tagger.tag(at: text.startIndex, unit: .paragraph, scheme: .sentimentScore)
        let score = Double(sentiment?.rawValue ?? "0") ?? 0

        return SentimentResult(score: score, label: score > 0 ? .positive : score < 0 ? .negative : .neutral)
    }

    /// テキストからキーワードを抽出する
    func extractKeywords(from text: String) -> [String] {
        let tagger = NLTagger(tagSchemes: [.nameType])
        tagger.string = text

        var keywords: [String] = []
        tagger.enumerateTags(in: text.startIndex..<text.endIndex, unit: .word, scheme: .nameType) { tag, range in
            let word = String(text[range])
            if tag != nil && word.count > 2 {
                keywords.append(word)
            }
            return true
        }

        return Array(Set(keywords))
    }

    /// テキストの言語を検出する
    func detectLanguage(for text: String) -> String? {
        let recognizer = NLLanguageRecognizer()
        recognizer.processString(text)
        return recognizer.dominantLanguage?.rawValue
    }

    /// 簡易的な習慣提案を生成する
    func suggestHabits(basedOn input: String) -> [String] {
        let suggestions = [
            "毎日10分の読書",
            "朝のストレッチ",
            "水分補給の記録",
            "就寝前のスマホ禁止",
            "毎日の散歩",
        ]

        // In a real implementation, this would use on-device ML
        return suggestions.shuffled().prefix(3).map { $0 }
    }
}

// MARK: - Supporting Types

struct SentimentResult {
    let score: Double
    let label: SentimentLabel
}

enum SentimentLabel: String {
    case positive = "positive"
    case negative = "negative"
    case neutral = "neutral"
}
