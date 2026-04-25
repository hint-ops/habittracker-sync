# Widget Extension セットアップ手順

このドキュメントは、作成済みの Widget 用 Swift ファイル (`HabitTrackerWidget/`) を Xcode プロジェクトに組み込み、ホーム画面ウィジェットを有効化する手順を示します。

## 概要

| 項目 | 値 |
|---|---|
| Widget ターゲット名 | `HabitTrackerWidget` |
| 言語 | Swift / SwiftUI + WidgetKit |
| データ共有方法 | App Group (`group.com.habittracker.widget`) + UserDefaults |
| 実装済みファイル | `HabitTrackerWidget/HabitTrackerWidgetBundle.swift`, `HabitsProgressWidget.swift`, `SharedSnapshot.swift`, `Info.plist` |

## 1. Widget Extension ターゲットを追加

1. Xcode で `HabitTracker.xcodeproj` を開く
2. メニュー: **File → New → Target…**
3. テンプレート: **Widget Extension** を選択 → Next
4. 設定:
   - **Product Name**: `HabitTrackerWidget`
   - **Team / Bundle Identifier**: メインアプリと揃える (例: `com.yourname.HabitTracker.HabitTrackerWidget`)
   - **Include Configuration App Intent**: チェックを外す (Static Configuration を利用)
   - **Include Live Activity**: 不要
5. Finish → "Activate" の確認では **Activate** を選択

Xcode が自動生成するデフォルトの `.swift` と `.plist` は **すべて削除** してください。代わりに本リポジトリ内の `HabitTrackerWidget/` フォルダにある以下のファイルを、新しく作成された `HabitTrackerWidget` ターゲットに追加します。

- `HabitTrackerWidgetBundle.swift`
- `HabitsProgressWidget.swift`
- `SharedSnapshot.swift`
- `Info.plist` (自動生成された物と置き換え OK)

**追加方法**: Project Navigator でターゲットを右クリック → **Add Files to "HabitTrackerWidget"…** → 上記ファイルを選択 → Target Membership で `HabitTrackerWidget` のみチェック。

## 2. App Group を両ターゲットに追加

### メインアプリ (`HabitTracker`) ターゲット
1. Project Navigator → プロジェクトを選択 → **Signing & Capabilities**
2. **+ Capability** → **App Groups** を追加
3. `+` で **`group.com.habittracker.widget`** を追加しチェック

### Widget Extension (`HabitTrackerWidget`) ターゲット
1. 同様に **Signing & Capabilities** → **+ Capability** → **App Groups**
2. 同じ ID `group.com.habittracker.widget` を追加しチェック

※ ID を変更したい場合は、以下 2 箇所も同じ値に書き換えてください:
- `HabitTracker/Services/WidgetDataService.swift` の `appGroupId`
- `HabitTrackerWidget/SharedSnapshot.swift` の `appGroupId`

## 3. Deployment Target

Widget のデプロイメントターゲットは **iOS 17.0 以上** を推奨 (`.containerBackground` 使用のため)。
メインアプリのターゲットと揃えるのが無難です。

## 4. ビルド & 実行

1. Xcode のスキームから `HabitTracker` (メインアプリ) を選び、シミュレータ/実機で実行
2. 一度でも習慣を追加・完了すると、App Group に Snapshot が書き込まれる
3. ホーム画面を長押し → `+` → `HabitTracker` → ウィジェットを追加
4. Small / Medium / Large の 3 サイズをサポート

## 5. トラブルシュート

- **ウィジェットが "Unable to Load" になる**: App Group ID が両ターゲットで一致しているか確認
- **データが古い**: アプリ側で `WidgetDataService.shared.refresh(habits:)` が呼ばれているか確認。追加・編集・削除・完了/取消で自動的に呼ばれる設計
- **背景が真っ白**: iOS 17 未満のデバイス。`containerBackground` は iOS 17+

## 6. 将来の拡張アイデア

- `AppIntent` による「ウィジェット上で習慣をチェック」インタラクション (iOS 17+)
- Lock Screen Widget (`accessoryCircular` / `accessoryRectangular`)
- StandBy Mode 対応
