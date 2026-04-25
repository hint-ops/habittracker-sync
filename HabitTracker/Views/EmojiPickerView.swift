import Foundation
import SwiftUI

// MARK: - Emoji Categories
enum EmojiCategory: String, CaseIterable {
    case smileys = "smileys"
    case people = "people"
    case animals = "animals"
    case food = "food"
    case activities = "activities"
    case travel = "travel"
    case objects = "objects"
    case symbols = "symbols"
    case flags = "flags"
    
    var displayName: String {
        switch self {
        case .smileys: return "😀 顔文字"
        case .people: return "👋 人物"
        case .animals: return "🐶 動物"
        case .food: return "🍎 食べ物"
        case .activities: return "⚽ 活動"
        case .travel: return "🚗 旅行"
        case .objects: return "💡 物"
        case .symbols: return "❤️ 記号"
        case .flags: return "🚩 旗"
        }
    }
}

// MARK: - Emoji Collection
struct EmojiCollection {
    static let categories: [EmojiCategory: [String]] = [
        .smileys: [
            "😀", "😃", "😄", "😁", "😆", "😅", "😂", "🤣", "😊", "😇",
            "🙂", "🙃", "😉", "😌", "😍", "🥰", "😘", "😗", "😙", "😚",
            "😋", "😛", "😝", "😜", "🤪", "🤨", "🧐", "🤓", "😎", "🥸",
            "🤩", "🥳", "😏", "😒", "😞", "😔", "😟", "😕", "🙁", "☹️",
            "😣", "😖", "😫", "😩", "🥺", "😢", "😭", "😤", "😠", "😡"
        ],
        .people: [
            "👋", "🤚", "🖐️", "✋", "🖖", "👌", "🤌", "🤏", "✌️", "🤞",
            "🤟", "🤘", "🤙", "👈", "👉", "👆", "🖕", "👇", "☝️", "👍",
            "👎", "✊", "👊", "🤛", "🤜", "👏", "🙌", "👐", "🤲", "🙏",
            "💪", "🦾", "🦿", "🦵", "🦶", "👂", "🦻", "👃", "🧠", "🫀",
            "🫁", "🦷", "🦴", "👀", "👁️", "👅", "👄", "💋", "🩸", "👶"
        ],
        .animals: [
            "🐶", "🐱", "🐭", "🐹", "🐰", "🦊", "🐻", "🐼", "🐨", "🐯",
            "🦁", "🐮", "🐷", "🐽", "🐸", "🐵", "🙈", "🙉", "🙊", "🐒",
            "🐔", "🐧", "🐦", "🐤", "🐣", "🐥", "🦆", "🦅", "🦉", "🦇",
            "🐺", "🐗", "🐴", "🦄", "🐝", "🐛", "🦋", "🐌", "🐞", "🐜",
            "🦗", "🕷️", "🕸️", "🦂", "🐢", "🐍", "🦎", "🦖", "🦕", "🐙"
        ],
        .food: [
            "🍏", "🍎", "🍐", "🍊", "🍋", "🍌", "🍉", "🍇", "🍓", "🫐",
            "🍈", "🍒", "🍑", "🍍", "🥝", "🍅", "🍆", "🥑", "🥦", "🥬",
            "🥒", "🌶️", "🫑", "🌽", "🥕", "🫒", "🧄", "🧅", "🥔", "🍠",
            "🥐", "🥯", "🍞", "🥖", "🥨", "🧀", "🥚", "🍳", "🧈", "🥞",
            "🧇", "🥓", "🥩", "🍗", "🍖", "🦴", "🌭", "🍔", "🍟", "🍕"
        ],
        .activities: [
            "⚽", "🏀", "🏈", "⚾", "🥎", "🎾", "🏐", "🏉", "🥏", "🎱",
            "🪀", "🏓", "🏸", "🏒", "🥅", "⛳", "🪁", "🏹", "🎣", "🤿",
            "🥊", "🥋", "🎽", "🛹", "🛼", "🛷", "⛸️", "🥌", "🎿", "⛷️",
            "🏂", "🪂", "🏋️", "🤼", "🤸", "⛹️", "🤺", "🤾", "🏌️", "🏇",
            "🧘", "🏄", "🏊", "🤽", "🚣", "🧗", "🚵", "🚴", "🏆", "🥇"
        ],
        .travel: [
            "🚗", "🚕", "🚙", "🚌", "🚎", "🏎️", "🚓", "🚑", "🚒", "🚐",
            "🛻", "🚚", "🚛", "🚜", "🦯", "🦽", "🦼", "🛴", "🚲", "🛵",
            "🏍️", "🛺", "🚨", "🚔", "🚍", "🚘", "🚖", "🚡", "🚠", "🚟",
            "🚃", "🚋", "🚞", "🚝", "🚄", "🚅", "🚈", "🚂", "🚆", "🚇",
            "🚊", "🚉", "✈️", "🛫", "🛬", "🛩️", "💺", "🛰️", "🚀", "🛸"
        ],
        .objects: [
            "💡", "🔦", "🏮", "🪔", "📔", "📕", "📖", "📗", "📘", "📙",
            "📚", "📓", "📒", "📃", "📜", "📄", "📰", "🗞️", "📑", "🔖",
            "🏷️", "💰", "🪙", "💴", "💵", "💶", "💷", "💸", "💳", "🧾",
            "💹", "✉️", "📧", "📨", "📩", "📤", "📥", "📦", "📫", "📪",
            "📬", "📭", "📮", "🗳️", "✏️", "✒️", "🖋️", "🖊️", "🖌️", "🖍️"
        ],
        .symbols: [
            "❤️", "🧡", "💛", "💚", "💙", "💜", "🖤", "🤍", "🤎", "💔",
            "❣️", "💕", "💞", "💓", "💗", "💖", "💘", "💝", "💟", "☮️",
            "✝️", "☪️", "🕉️", "☸️", "✡️", "🔯", "🕎", "☯️", "☦️", "🛐",
            "⛎", "♈", "♉", "♊", "♋", "♌", "♍", "♎", "♏", "♐",
            "♑", "♒", "♓", "🆔", "⚛️", "🉑", "☢️", "☣️", "📴", "📳"
        ],
        .flags: [
            "🚩", "🎌", "🏴", "🏳️", "🏳️‍🌈", "🏳️‍⚧️", "🏴‍☠️", "🇦🇨", "🇦🇩", "🇦🇪",
            "🇦🇫", "🇦🇬", "🇦🇮", "🇦🇱", "🇦🇲", "🇦🇴", "🇦🇶", "🇦🇷", "🇦🇸", "🇦🇹",
            "🇦🇺", "🇦🇼", "🇦🇽", "🇦🇿", "🇧🇦", "🇧🇧", "🇧🇩", "🇧🇪", "🇧🇫", "🇧🇬",
            "🇧🇭", "🇧🇮", "🇧🇯", "🇧🇱", "🇧🇲", "🇧🇳", "🇧🇴", "🇧🇶", "🇧🇷", "🇧🇸",
            "🇧🇹", "🇧🇻", "🇧🇼", "🇧🇾", "🇧🇿", "🇨🇦", "🇨🇨", "🇨🇩", "🇨🇫", "🇨🇬"
        ]
    ]
    
    // Preset emojis for common habits
    static let habitPresets: [(String, String)] = [
        ("💪", "筋トレ"),
        ("🏃", "ランニング"),
        ("🧘", "ヨガ"),
        ("🚴", "サイクリング"),
        ("🏊", "水泳"),
        ("🌅", "早起き"),
        ("📚", "読書"),
        ("✍️", "日記"),
        ("💧", "水分補給"),
        ("🥗", "ヘルシー食"),
        ("😴", "睡眠"),
        ("🧹", "掃除"),
        ("🎯", "目標設定"),
        ("🧠", "瞑想"),
        ("🎸", "楽器練習"),
        ("💊", "サプリメント"),
        ("🚶", "ウォーキング"),
        ("🎨", "創作活動"),
        ("📱", "スクリーンタイム制限"),
        ("💰", "家計簿")
    ]
    
    static func getEmojis(for category: EmojiCategory) -> [String] {
        return categories[category] ?? []
    }
}

// MARK: - Emoji Picker View
struct EmojiPickerView: View {
    @Binding var selectedEmoji: String
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedCategory: EmojiCategory = .smileys
    @State private var searchText = ""
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search bar
                SearchBar(text: $searchText)
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                
                // Quick presets for habits
                if searchText.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("よく使う絵文字")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(EmojiCollection.habitPresets, id: \.0) { emoji, name in
                                    Button(action: {
                                        selectedEmoji = emoji
                                        dismiss()
                                    }) {
                                        VStack(spacing: 4) {
                                            Text(emoji)
                                                .font(.system(size: 36))
                                            Text(name)
                                                .font(.caption2)
                                                .foregroundColor(.secondary)
                                        }
                                        .frame(width: 60, height: 70)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)
                                                .fill(selectedEmoji == emoji ? Color.turquoise.opacity(0.2) : Color.gray.opacity(0.1))
                                        )
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                // Category selector
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(EmojiCategory.allCases, id: \.self) { category in
                            Button(action: {
                                selectedCategory = category
                            }) {
                                Text(category.displayName)
                                    .font(.subheadline)
                                    .fontWeight(selectedCategory == category ? .semibold : .regular)
                                    .foregroundColor(selectedCategory == category ? .white : .primary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule()
                                            .fill(selectedCategory == category ? Color.turquoise : Color.gray.opacity(0.2))
                                    )
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }
                
                // Emoji grid
                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
                        let emojis = searchText.isEmpty 
                            ? EmojiCollection.getEmojis(for: selectedCategory)
                            : EmojiCollection.categories.values.flatMap { $0 }.filter { $0.contains(searchText) }
                        
                        ForEach(emojis, id: \.self) { emoji in
                            Button(action: {
                                selectedEmoji = emoji
                                dismiss()
                            }) {
                                Text(emoji)
                                    .font(.system(size: 32))
                                    .frame(width: 50, height: 50)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(selectedEmoji == emoji ? Color.turquoise.opacity(0.3) : Color.clear)
                                    )
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("絵文字を選択")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
            }
        }
    }
}
