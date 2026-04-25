# 習慣トラッカー - SwiftUI iOSアプリ

React Native/ExpoからSwiftUIへの移行プロジェクト

## 機能

- **習慣トラッカー**: 日々の習慣を追跡し、連続記録（ストリーク）を管理
- **TODOリスト**: タスク管理、メモ機能付き、優先度設定
- **トレーニング＆食事管理**: 運動記録と食事の栄養素管理
- **日記**: 気分トラッキング付き日記機能

## 技術スタック

- Swift 5.9+
- SwiftUI
- iOS 17.0+
- UserDefaults（データ永続化）

## プロジェクト構造

```
Sources/HabitTracker/
├── HabitTrackerApp.swift    # アプリエントリーポイント
├── Models/
│   ├── Habit.swift           # 習慣モデル
│   ├── Todo.swift            # TODOモデル
│   ├── Workout.swift         # トレーニング・食事モデル
│   └── Diary.swift           # 日記モデル
├── ViewModels/
│   ├── HabitsViewModel.swift
│   ├── TodosViewModel.swift
│   ├── WorkoutViewModel.swift
│   └── DiaryViewModel.swift
├── Views/
│   ├── HabitsView.swift
│   ├── TodosView.swift
│   ├── WorkoutView.swift
│   └── DiaryView.swift
└── Services/
    └── DataService.swift     # データ永続化サービス
```

## ビルド方法

### Xcodeを使用する場合

1. ターミナルでプロジェクトフォルダに移動:
```bash
cd "/Users/hint/Projects/Develop/習慣-iOS"
```

2. Xcodeプロジェクトを生成して開く:
```bash
open Package.swift
```

または、Xcodeで「File」→「Open」で `習慣-iOS` フォルダを選択

3. iOS 17.0以上のシミュレータまたは実機を選択してビルド

### コマンドラインを使用する場合

```bash
# ビルド
swift build

# テスト
swift test
```

## データ永続化

すべてのデータはUserDefaultsにJSON形式で保存されます:
- 習慣データ
- TODOリスト
- トレーニング記録
- 食事記録
- 日記エントリー

## カスタマイズ

### カラーテーマ

`HabitTrackerApp.swift`の`Color`拡張を編集:

```swift
extension Color {
    static let turquoise = Color(red: 69/255, green: 183/255, blue: 209/255)
    static let progressGreen = Color(red: 76/255, green: 175/255, blue: 80/255)
    static let warmGray = Color(red: 245/255, green: 245/255, blue: 245/255)
}
```

## 機能詳細

### 習慣トラッカー
- アイコンとカラーカスタマイズ
- 週間スケジュール設定
- 連続記録表示
- 達成率プログレスサークル
- ハプティックフィードバック

### TODOリスト
- 優先度設定（低/中/高）
- メモ機能
- 完了済みタスクの折りたたみ表示

### トレーニング管理
- 運動タイプ選択（ランニング、ジム、ヨガなど）
- 運動時間と強度記録
- カロリー消費計算
- 栄養素追跡（タンパク質、炭水化物、脂質）

### 日記
- 5段階気分スケール
- 気分分布チャート
- タグ付け機能
- 日付選択カレンダー

## 既知の問題

- Package.swiftで`executableTarget`を使用しているため、Xcodeプロジェクトとして直接ビルドする場合は手動で設定が必要な場合があります
- 本番環境ではCoreDataへの移行を推奨

## 将来の改善点

- [ ] CoreDataへの移行
- [ ] iCloud同期
- [ ] 通知/リマインダー機能
- [ ] ダークモード対応
- [ ] ウィジェットサポート
- [ ] Apple Watch対応

## ライセンス

MIT License
