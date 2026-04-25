# スポーツ別スキルツリー設計

## 概要

汎用「身体能力スキルツリー」と分離し、**各競技の専門技術・戦術・競技特有身体能力**をスキルツリーとして体系化する。

**設計方針**
- スポーツ別ツリーの前提条件に汎用ツリーのスキルを指定できる
- カテゴリはその競技の技術軸を表現
- 各スポーツツリーは独立したカタログとして実装可能

---

## 汎用ツリー ↔ スポーツ別ツリーの連携

| 汎用スキル | 前提Lv | 連携するスポーツスキル群 |
|-----------|--------|------------------------|
| `foot.arch` | Lv1 | サッカー/バスケ ボール操作基盤 |
| `ankle.elastic` | Lv2 | サッカー高速ドリブル / バスケファーストステップ / ランニングスプリント |
| `hip.internalRotation` | Lv2 | サッカー切り返し / バスケクロス / テニスフォア |
| `core.iap`+`core.lateralStab` | Lv2 | 全スポーツ 体幹安定スキル群 |
| `breath.rhythmSync` | Lv2 | ランニングLT走 / 水泳呼吸 |
| `agility.cutStep` | Lv3 | サッカー1対1 / バスケドライブ / テニス方向転換 |
| `neuro.dualTask` | Lv3 | 全スポーツ 戦術判断スキル群 |
| `strength.explosive` | Lv3 | 全スポーツ パワースキル群 |
| `endurance.tempo` | Lv3 | サッカー90分 / ランニングレース |
| `flexibility.dynamicStretch` | Lv1 | 全スポーツ エントリー前提 |
| `recovery.loadManagement` | Lv2 | 全スポーツ 週間計画スキル群 |

---

## 1. サッカースキルツリー

### カテゴリ（7列）

| posX | カテゴリID | 名称 |
|------|-----------|------|
| 0 | `soccer.touch` | ボールタッチ |
| 1 | `soccer.dribble` | ドリブル |
| 2 | `soccer.pass` | パス |
| 3 | `soccer.shoot` | シュート |
| 4 | `soccer.defense` | 守備 |
| 5 | `soccer.tactics` | 戦術・ポジション |
| 6 | `soccer.physical` | サッカー身体能力 |
| 7 | `soccer.mental` | ゲームIQ・メンタル |

### スキル詳細

#### [0] ボールタッチ
- `soc.touch.sole` (Lv0): 足裏タッチ — 前提: `foot.arch` Lv1
- `soc.touch.insideOutside` (Lv1): イン・アウトタッチ — 前提: `soc.touch.sole`
- `soc.touch.lift` (Lv2): リフティング（各部位連続） — 前提: `soc.touch.sole` + `ankle.dorsiflex` Lv1
- `soc.touch.aerial` (Lv3): 空中球制御（トラップ） — 前提: `soc.touch.lift` + `balance.dynamic` Lv2
- `soc.touch.weakFoot` (Lv4): 利き足以外での制御 — 前提: `soc.touch.insideOutside`

#### [1] ドリブル
- `soc.drib.basic` (Lv0): 基本ドリブル（走りながら運ぶ） — 前提: `soc.touch.insideOutside` + `hip.neutral` Lv1
- `soc.drib.scissors` (Lv1): シザース（フェイント） — 前提: `soc.drib.basic` + `hip.internalRotation` Lv2
- `soc.drib.stepOver` (Lv2): ステップオーバー — 前提: `soc.drib.basic` + `agility.ladderBasic` Lv2
- `soc.drib.cut` (Lv3): カットイン・突破 — 前提: `soc.drib.scissors` + `agility.cutStep` Lv3
- `soc.drib.speed` (Lv4): 高速ドリブル（カウンター起点） — 前提: `soc.drib.basic` + `ankle.elastic` Lv2 + `strength.explosive` Lv2

#### [2] パス
- `soc.pass.inside` (Lv0): インサイドパス — 前提: `soc.touch.sole` + `hip.neutral` Lv1
- `soc.pass.long` (Lv1): ロングパス（30m以上） — 前提: `soc.pass.inside` + `hip.glute` Lv2
- `soc.pass.first` (Lv2): ワンタッチパス — 前提: `soc.pass.inside` + `neuro.reactive` Lv2
- `soc.pass.through` (Lv3): スルーパス — 前提: `soc.pass.first` + `soc.tactics.movement` Lv2
- `soc.pass.cross` (Lv4): クロス — 前提: `soc.pass.long` + `scapula.armSwing` Lv2

#### [3] シュート
- `soc.shoot.inside` (Lv0): インサイドシュート — 前提: `soc.pass.inside` + `hip.glute` Lv2
- `soc.shoot.laces` (Lv1): レース（パワー遠距離） — 前提: `soc.shoot.inside` + `ankle.elastic` Lv2 + `strength.explosive` Lv2
- `soc.shoot.volley` (Lv2): ボレー — 前提: `soc.touch.aerial` + `neuro.reactive` Lv2 + `balance.landing` Lv2
- `soc.shoot.free` (Lv3): FK・PK — 前提: `soc.shoot.laces` + `breath.nasal` Lv2
- `soc.shoot.chip` (Lv4): チップ・ループ — 前提: `soc.shoot.inside` + `flexibility.ankleDorsiflex` Lv2

#### [4] 守備
- `soc.def.press` (Lv0): プレッシング — 前提: `agility.ladderBasic` Lv1 + `endurance.baseAerobic` Lv1
- `soc.def.tackle` (Lv1): タックル — 前提: `soc.def.press` + `hip.internalRotation` Lv2 + `balance.dynamic` Lv2
- `soc.def.mark` (Lv2): マーキング — 前提: `soc.def.press` + `neuro.visualReaction` Lv2
- `soc.def.cover` (Lv3): カバーリング — 前提: `soc.def.mark` + `soc.tactics.positioning` Lv2
- `soc.def.anticipate` (Lv4): 読み・インターセプト — 前提: `soc.def.mark` + `neuro.dualTask` Lv3 + `agility.gameDecision` Lv3

#### [5] 戦術・ポジション
- `soc.tactics.formation` (Lv0): フォーメーション理解 — 前提: なし（知識スキル）
- `soc.tactics.positioning` (Lv1): ポジショニング — 前提: `soc.tactics.formation` + `neuro.cross` Lv1
- `soc.tactics.movement` (Lv2): オフ・ザ・ボール — 前提: `soc.tactics.positioning` + `endurance.ltRun` Lv2
- `soc.tactics.switch` (Lv3): スイッチプレー — 前提: `soc.tactics.movement` + `soc.pass.long`
- `soc.tactics.pressSys` (Lv4): チームプレス戦術 — 前提: `soc.def.press` + `soc.tactics.movement` + `endurance.tempo` Lv3

#### [6] サッカー身体能力
- `soc.phy.sprint10` (Lv0): 10mダッシュ — 前提: `strength.explosive` Lv2
- `soc.phy.repeated` (Lv1): 反復高速走 — 前提: `soc.phy.sprint10` + `strength.deceleration` Lv2 + `endurance.ltRun` Lv2
- `soc.phy.jumpHeader` (Lv2): ジャンプ・ヘディング — 前提: `strength.explosive` Lv2 + `balance.landing` Lv2 + `core.antiExtension` Lv2
- `soc.phy.hold` (Lv3): ボール保持・体乗り — 前提: `soc.drib.basic` + `core.iap` Lv2 + `strength.squatPattern` Lv2
- `soc.phy.full90` (Lv4): 90分フル出場体力 — 前提: `soc.phy.repeated` + `endurance.tempo` Lv3 + `recovery.loadManagement` Lv2

#### [7] ゲームIQ・メンタル
- `soc.mental.scan` (Lv0): スキャン（肩越し周囲確認） — 前提: `neuro.visualReaction` Lv1
- `soc.mental.space` (Lv1): スペース認識 — 前提: `soc.mental.scan` + `soc.tactics.positioning`
- `soc.mental.decision` (Lv2): 判断速度（パス・ドリブル・シュート選択） — 前提: `soc.mental.space` + `agility.gameDecision` Lv3
- `soc.mental.pressure` (Lv3): PK・重要局面メンタル — 前提: `soc.shoot.free` + `breath.co2Tolerant` Lv2 + `recovery.mentalReset` Lv2
- `soc.mental.lead` (Lv4): リーダーシップ・コミュニケーション — 前提: `soc.mental.decision` + `neuro.dualTask` Lv3

---

## 2. ランニングスキルツリー

### カテゴリ（7列）

| posX | カテゴリID | 名称 |
|------|-----------|------|
| 0 | `run.form` | フォーム・動作 |
| 1 | `run.pace` | ペース・スピード |
| 2 | `run.dist` | 持久力・距離 |
| 3 | `run.race` | レース戦略 |
| 4 | `run.ter` | 起伏・路面対応 |
| 5 | `run.mental` | メンタル・集中度 |
| 6 | `run.xt` | クロストレーニング |

### スキル詳細

#### [0] フォーム・動作
- `run.form.midfoot` (Lv0): 中足部接地 — 前提: `foot.ballLoad` Lv1 + `ankle.dorsiflex` Lv1
- `run.form.lean` (Lv1): 前方傾斜（5度） — 前提: `hip.neutral` Lv1 + `core.iap` Lv1
- `run.form.arm` (Lv2): 腕振り最適化（肩甲骨主導） — 前提: `scapula.armSwing` Lv2 + `core.thoracicRotation` Lv2
- `run.form.cadence` (Lv3): ピッチ170-180 — 前提: `neuro.rhythm` Lv2 + `run.form.midfoot`
- `run.form.relax` (Lv4): リラックス走（不要筋緊張排除） — 前提: `run.form.cadence` + `breath.rhythmSync` Lv2 + `scapula.depress` Lv1

#### [1] ペース・スピード
- `run.pace.easy` (Lv0): イージーペース（会話可能） — 前提: `endurance.baseAerobic` Lv1
- `run.pace.lt` (Lv1): LTペース — 前提: `endurance.ltRun` Lv1 + `breath.nasal` Lv1
- `run.pace.tempo` (Lv2): テンポペース — 前提: `run.pace.lt` + `endurance.tempo` Lv1
- `run.pace.interval` (Lv3): インターバルペース — 前提: `run.pace.lt` + `endurance.interval` Lv1 + `strength.explosive` Lv1
- `run.pace.sprint` (Lv4): スプリントフィニッシュ — 前提: `run.pace.tempo` + `strength.explosive` Lv3 + `ankle.elastic` Lv2

#### [2] 持久力・距離
- `run.dist.5k` (Lv0): 5km完走 — 前提: `endurance.baseAerobic` Lv1
- `run.dist.10k` (Lv1): 10km完走 — 前提: `run.dist.5k` + `endurance.ltRun` Lv1
- `run.dist.half` (Lv2): ハーフマラソン — 前提: `run.dist.10k` + `endurance.tempo` Lv2 + `run.form.relax` Lv2
- `run.dist.full` (Lv3): フルマラソン — 前提: `run.dist.half` + `endurance.longRun` Lv2 + `recovery.loadManagement` Lv2
- `run.dist.ultra` (Lv4): ウルトラ・駅伝 — 前提: `run.dist.full` + `endurance.longRun` Lv4 + `recovery.mentalReset` Lv2

#### [3] レース戦略
- `run.race.split` (Lv0): スプリット管理（1kmごと） — 前提: `run.pace.easy` Lv1 + `neuro.rhythm` Lv1
- `run.race.negative` (Lv1): ネガティブスプリット — 前提: `run.race.split` + `run.pace.lt` Lv2 + `endurance.tempo` Lv2
- `run.race.peak` (Lv2): ピーキング（本番仕上げ） — 前提: `run.race.negative` + `recovery.loadManagement` Lv2
- `run.race.tactics` (Lv3): 集団走の駆け引き — 前提: `run.race.split` + `neuro.dualTask` Lv2
- `run.race.weather` (Lv4): 気象対応（暑さ・風・雨） — 前提: `run.race.tactics` + `breath.co2Tolerant` Lv2 + `recovery.hydration` Lv2

#### [4] 起伏・路面対応
- `run.ter.uphill` (Lv0): 坂道走法（上り） — 前提: `hip.psoasKick` Lv2 + `run.form.lean` Lv1
- `run.ter.downhill` (Lv1): 下り坂制御 — 前提: `run.ter.uphill` + `strength.deceleration` Lv2 + `balance.landing` Lv2
- `run.ter.trail` (Lv2): トレイル走 — 前提: `run.ter.downhill` + `balance.unstableSurface` Lv2 + `foot.proprioception` Lv2
- `run.ter.track` (Lv3): トラック走 — 前提: `neuro.rhythm` Lv2 + `run.form.cadence` Lv2
- `run.ter.treadmill` (Lv4): トレッドミル走 — 前提: `run.form.cadence` Lv2 + `neuro.rhythm` Lv1

#### [5] メンタル・集中度
- `run.men.focus` (Lv0): フォーカス維持（30分+） — 前提: `neuro.rhythm` Lv1 + `breath.diaphragm` Lv1
- `run.men.pain` (Lv1): 痛みとの付き合い — 前提: `run.men.focus` + `breath.hypoxic` Lv2 + `endurance.ltRun` Lv2
- `run.men.boredom` (Lv2): 単調性耐性 — 前提: `run.men.focus` + `endurance.longRun` Lv1
- `run.men.goal` (Lv3): 目標設定と達成感 — 前提: `run.men.pain` + `run.dist.10k`
- `run.men.identity` (Lv4): ランナーアイデンティティ — 前提: `run.men.goal` + `run.dist.half` + `recovery.mentalReset` Lv2

#### [6] クロストレーニング
- `run.xt.swim` (Lv0): 水泳クロス — 前提: `endurance.baseAerobic` Lv1 + `breath.diaphragm` Lv1
- `run.xt.bike` (Lv1): サイクリング — 前提: `run.xt.swim` + `hip.glute` Lv1 + `endurance.baseAerobic` Lv1
- `run.xt.strength` (Lv2): ランナー筋トレ — 前提: `run.xt.bike` + `strength.squatPattern` Lv2 + `core.antiExtension` Lv2
- `run.xt.yoga` (Lv3): ヨガ・柔軟 — 前提: `run.xt.strength` + `flexibility.staticRecovery` Lv2 + `recovery.softTissue` Lv2
- `run.xt.plan` (Lv4): 週間計画立案 — 前提: `run.xt.yoga` + `recovery.loadManagement` Lv2 + `run.race.split` Lv1

---

## 3. バスケットボールスキルツリー（概要）

### カテゴリ（6列）
`bkb.dribble` | `bkb.shoot` | `bkb.pass` | `bkb.defense` | `bkb.physical` | `bkb.mental`

### 主要スキル群
- **ドリブル**: コントロールドリブル → クロスオーバー → ビハインド → スピンムーブ → フルコートドライブ
- **シュート**: レイアップ → フローター → セットシュート → ジャンパー → 3P
- **パス**: チェストパス → バウンスパス → ノールック → アリーオップ → ディフェンス読みパス
- **守備**: 守備姿勢 → スライド → フルコートプレス → リバウンド → ヘルプディフェンス
- **身体能力**: 垂直跳 → 横移動速度 → 4Qスタミナ → 接触耐性 → ダンク到達
- **ゲームIQ**: コートスキャン → ピック&ロール → スペース読み → タイムマネジメント → チームオフェンス指揮

前提汎用スキル: `foot.arch`, `hip.neutral`, `core.iap`, `agility.carioca`, `strength.explosive`, `balance.landing`, `neuro.dualTask`, `endurance.ltRun`, `flexibility.shoulderOverhead`

---

## 4. 水泳スキルツリー（概要）

### カテゴリ（6列）
`swim.freestyle` | `swim.breast` | `swim.back` | `swim.fly` | `swim.turn` | `swim.race`

### 主要スキル群
- **クロール**: キック → 片手漕ぎ → 両手漕ぎ・ローテーション → 呼吸タイミング → 6ビートキック完走
- **平泳ぎ**: キック → 引き → グライド → タイミング統合 → 波平
- **背泳ぎ**: 仰向け浮き → キック → ローテーション → スタートターン → 背泳ぎ完走
- **バタフライ**: イルカキック → プル → 片手ドリル → 両手統合 → 100m完走
- **ターン・スタート**: 壁タッチ → フリップターン → バタフライターン → スタートダイブ → 水中ストリームライン
- **レース**: 25mTT → 50mTT → 100m維持 → 200m配分 → 400m以上の endurance 種目

前提汎用スキル: `breath.diaphragm`, `breath.nasal`, `breath.rhythmSync`, `scapula.independent`, `scapula.overhead`, `core.iap`, `core.thoracicRotation`, `hip.glute`, `endurance.baseAerobic`, `endurance.ltRun`

---

## 実装設計メモ

### データモデル案

```swift
// 汎用スキルとスポーツ別スキルを区別する方法
enum SkillTreeType: String, Codable {
    case general = "汎用身体能力"
    case soccer = "サッカー"
    case running = "ランニング"
    case basketball = "バスケットボール"
    case swimming = "水泳"
}

// NeuralSkillに treeType フィールドを追加
// または別モデル SportSpecificSkill を作成

// 前提条件の拡張
// 現在: [String] (汎用スキルIDのみ)
// 提案: 前提にレベル条件も含める
struct Prerequisite {
    let skillID: String
    let minLevel: SkillLevel  // デフォルト aware(Lv1)
}
```

### UI設計案

- **ツリー選択タブ**: 汎用 / サッカー / ランニング / バスケ / 水泳
- **汎用ツリー内**: カテゴリ12列の大きなツリー（横スクロール必須）
- **スポーツ別ツリー**: 競技に応じたカテゴリ数（6-8列）
- **連携表示**: スポーツ別スキル詳細画面で「必要な汎用スキル」を色付き表示
  - 緑: 既に満たしている前提
  - 橙: 解放済みだがレベル不足
  - 灰: 未解放
- **全体ダッシュボード**: 各ツリーの総合XP・習得率を1画面で確認
