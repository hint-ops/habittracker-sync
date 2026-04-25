# 身体能力スキルツリー設計

## 概要

既存の「神経スキルツリー」を**「汎用身体能力ツリー」**として再構築・大幅拡張する。
すべてのスポーツの土台となる身体的能力を、カテゴリ別スキルツリーとして体系化する。

**設計方針**
- 既存7カテゴリ（足首・足底, 股関節, 体幹・脊柱, 肩甲骨・上肢, 神経協調, バランス, 呼吸）を保持・拡張
- 新カテゴリを追加：筋力・パワー, 持久力, 柔軟性・可動域, 敏捷性・反応, 回復・ケア
- 各カテゴリは縦軸（posY）で深度、横軸（posX）でカテゴリを表現
- 前提スキル（prerequisites）でツリー構造を形成
- スポーツ別ツリーはこの汎用ツリーの習得状況を前提条件にできるように設計

---

## ツリー全体構造

```
横軸（posX）: カテゴリ列
縦軸（posY）: 深度（0=基礎 → 4=応用）

[0]足首・足底  [1]股関節  [2]体幹・脊柱  [3]肩甲骨・上肢  [4]神経協調  [5]バランス  [6]呼吸  [7]筋力・パワー  [8]持久力  [9]柔軟性  [10]敏捷性  [11]回復・ケア
      │           │           │             │            │           │          │           │            │            │            │
     base       base        base          base         base        base       base        base         base         base         base
      │           │           │             │            │           │          │           │            │            │            │
    Lv1         Lv1         Lv1           Lv1          Lv1         Lv1        Lv1         Lv1          Lv1          Lv1          Lv1
      │           │           │             │            │           │          │           │            │            │            │
    Lv2         Lv2         Lv2           Lv2          Lv2         Lv2        Lv2         Lv2          Lv2          Lv2          Lv2
      │           │           │             │            │           │          │           │            │            │            │
    Lv3         Lv3         Lv3           Lv3          Lv3         Lv3        Lv3         Lv3          Lv3          Lv3          Lv3
      │           │           │             │            │           │          │           │            │            │            │
    Lv4         Lv4         Lv4           Lv4          Lv4         Lv4        Lv4         Lv4          Lv4          Lv4          Lv4
```

---

## カテゴリ定義

| posX | カテゴリID | 名称 | テーマ | 既存/新規 |
|------|-----------|------|--------|----------|
| 0 | `footAnkle` | 足首・足底 | 接地・推進の起点 | 既存 |
| 1 | `hip` | 股関節 | 推進・方向転換の核 | 既存 |
| 2 | `core` | 体幹・脊柱 | 力の伝達軸 | 既存 |
| 3 | `scapula` | 肩甲骨・上肢 | 上肢の可動・連動 | 既存 |
| 4 | `coordination` | 神経協調 | 脳-身体連携 | 既存 |
| 5 | `balance` | バランス | 静的・動的平衡 | 既存 |
| 6 | `breathing` | 呼吸 | 酸素運搬・副交感 | 既存 |
| 7 | `strength` | 筋力・パワー | 最大筋力・瞬発力 | **新規** |
| 8 | `endurance` | 持久力 | 有酸素・無酸素耐力 | **新規** |
| 9 | `flexibility` | 柔軟性・可動域 | 関節可動域・伸展 | **新規** |
| 10 | `agility` | 敏捷性・反応 | 切り返し・反応速度 | **新規** |
| 11 | `recovery` | 回復・ケア | 超回復・怪我防止 | **新規** |

---

## 各カテゴリ詳細スキル定義

### [0] 足首・足底（既存維持・拡張）

| ID | 名称 | subtitle | posX | posY | prerequisites | 概要 |
|----|------|----------|------|------|---------------|------|
| `foot.arch` | 足底アーチ制御 | 内側縦アーチを意識的に保つ | 0 | 0 | — | 母趾球・小趾球・踵の三点接地。衝撃吸収と推進力の土台 |
| `foot.ballLoad` | 母趾球加重 | 親指側に重心を乗せる | 0 | 1 | `foot.arch` | 着地後の蹴り出しで母趾球に体重集約。膝・股関節の連動基盤 |
| `ankle.dorsiflex` | 足首背屈維持 | つま先を上に保つ | 0 | 2 | `foot.arch` | スイング期の背屈維持。着地衝撃吸収時間短縮 |
| `ankle.elastic` | 足首弾性反発 | アキレス腱の弾み | 0 | 3 | `foot.ballLoad` + `ankle.dorsiflex` | 接地→離地を0.2秒以内。腱バネの省エネ走法 |
| `foot.proprioception` | 足底固有受容 | 目を閉じて重心察知 | 0 | 4 | `foot.arch` + `balance.singleLeg` | 足裏の感覚受容器を鍛え、不安定面での適応力向上 |

### [1] 股関節（既存維持・拡張）

| ID | 名称 | subtitle | posX | posY | prerequisites | 概要 |
|----|------|----------|------|------|---------------|------|
| `hip.neutral` | 骨盤中立位 | 前傾・後傾のない位置 | 1 | 0 | — | 立位・走行中の骨盤中立。腹圧と殿筋のバランス |
| `hip.glute` | 殿筋主導伸展 | お尻で地面を押す | 1 | 1 | `hip.neutral` | 股関節伸展を大殿筋で。膝過負荷軽減・推進力向上 |
| `hip.internalRotation` | 股関節内旋切替 | 内旋→外旋のキレ | 1 | 2 | `hip.glute` | 着地足の内旋→離地時外旋。切り返し・クロスオーバー基盤 |
| `hip.psoasKick` | 腸腰筋キック | 膝を前に運ぶ力 | 1 | 3 | `hip.internalRotation` | 腸腰筋で膝を胸に引き上げ。スプリント・階段登りに決定的 |
| `hip.adductor` | 内転筋安定 | 太もも内側の締め | 1 | 4 | `hip.neutral` | 着地時の膝内側崩れ防止。怪我リスク低減 |

### [2] 体幹・脊柱（既存維持・拡張）

| ID | 名称 | subtitle | posX | posY | prerequisites | 概要 |
|----|------|----------|------|------|---------------|------|
| `core.iap` | 腹腔内圧(IAP) | お腹を膨らませ続ける | 2 | 0 | — | 横隔膜・骨盤底・腹横筋・多裂筋の風船状圧。四肢への力伝達土台 |
| `core.drawIn` | ドローイン維持 | 下腹部の軽い引き込み | 2 | 1 | `core.iap` | 腹横筋薄く固める。腰椎保護＋骨盤安定 |
| `core.thoracicRotation` | 胸椎回旋独立 | 肋骨エリアだけを捻る | 2 | 2 | `core.drawIn` | 腰椎を固定し胸椎だけ回旋。腕振り・投球・サーブのハブ |
| `core.antiExtension` | 抗伸展コントロール | 反り腰を防ぐ | 2 | 3 | `core.drawIn` | 走行・加速時の腰椎ロック。腹筋群の無意識的制御 |
| `core.lateralStab` | 側方安定 | 片脚立ちで骨盤水平 | 2 | 4 | `core.iap` + `balance.singleLeg` | 片脚支持期の骨盤横ブレ防止。トレンデレンブルグ防止 |

### [3] 肩甲骨・上肢（既存維持・拡張）

| ID | 名称 | subtitle | posX | posY | prerequisites | 概要 |
|----|------|----------|------|------|---------------|------|
| `scapula.depress` | 肩甲骨下制 | 肩を下げて固定 | 3 | 0 | — | 僧帽筋上部リラックス・肩甲骨下方引き。可動域拡大・肩こり防止 |
| `scapula.independent` | 肩甲骨独立稼働 | 腕と肩甲骨を分離 | 3 | 1 | `scapula.depress` | 肩関節症候群予防・スイング動作の精密化 |
| `scapula.armSwing` | 腕振り連動 | 肩甲骨主導の腕振り | 3 | 2 | `scapula.independent` + `core.thoracicRotation` | 肩甲骨前後スライドで腕振り。胸椎回旋と連動し走行推進補助 |
| `scapula.overhead` | 頭上可動 | 腕を真上に伸ばす | 3 | 3 | `scapula.independent` | 肩関節屈曲180度＋肩甲骨上方回旋。インピンジメント回避 |
| `scapula.pullPower` | 引き込みパワー | 懸垂・ローイングの起点 | 3 | 4 | `scapula.depress` + `strength.upperPull` | ラット・菱形筋の引き力。水泳・クライミング・格闘技に必須 |

### [4] 神経協調（既存維持・拡張）

| ID | 名称 | subtitle | posX | posY | prerequisites | 概要 |
|----|------|----------|------|------|---------------|------|
| `neuro.bilateral` | 左右独立制御 | 左右違う動きを同時に | 4 | 0 | — | 右手円・左手三角など。脳梁を通じた左右半球協応 |
| `neuro.cross` | クロスモーション | 右腕と左脚の連動 | 4 | 1 | `neuro.bilateral` | 対角四肢の同時動作。歩行・走行の基本パターン |
| `neuro.rhythm` | リズム合致 | 一定ピッチを保つ | 4 | 2 | `neuro.cross` | 内部メトロノーム。BPM170-180の一定接地。呼吸・腕振り同期 |
| `neuro.reactive` | 反応的バランス | 外乱への瞬時対応 | 4 | 3 | `neuro.cross` + `balance.landing` | 段差・押し・滑りなど200ms以内で姿勢回復。怪我予防 |
| `neuro.dualTask` | デュアルタスク走行 | 走りながら別作業 | 4 | 4 | `neuro.rhythm` + `breath.rhythmSync` | 走行中にパス受け・方向確認。競技的認知負荷対応 |

### [5] バランス（既存維持・拡張）

| ID | 名称 | subtitle | posX | posY | prerequisites | 概要 |
|----|------|----------|------|------|---------------|------|
| `balance.singleLeg` | 片脚立位維持 | 30秒揺れずに立つ | 5 | 0 | — | 静止立位で片脚30秒以上。足底・股関節・体幹の総合指標 |
| `balance.dynamic` | 動的バランス | 動きながら崩れない | 5 | 1 | `balance.singleLeg` + `core.lateralStab` | ランジ・片脚スクワット・階段下り。競技場面再現 |
| `balance.closedEyes` | 閉眼バランス | 視覚に頼らず立つ | 5 | 2 | `balance.singleLeg` | 視覚遮断下の平衡維持。前庭・体性感覚精度向上 |
| `balance.landing` | 着地吸収 | ジャンプ着地を静かに | 5 | 3 | `balance.dynamic` + `ankle.elastic` | 膝・股関節・足首の3関節衝撃分散。膝靱帯損傷予防 |
| `balance.unstableSurface` | 不安定面バランス | ボード・砂地で維持 | 5 | 4 | `balance.dynamic` + `foot.proprioception` | プロピオセプション＋前庭系の統合。サーフィン・スキー基盤 |

### [6] 呼吸（既存維持・拡張）

| ID | 名称 | subtitle | posX | posY | prerequisites | 概要 |
|----|------|----------|------|------|---------------|------|
| `breath.diaphragm` | 横隔膜呼吸 | 腹を膨らませて吸う | 6 | 0 | — | 腹（横隔膜主導）呼吸。酸素摂取効率UP・肩甲骨周辺緊張緩和 |
| `breath.nasal` | 鼻呼吸維持 | 口を閉じたまま走る | 6 | 1 | `breath.diaphragm` | 運動中鼻呼吸。CO2耐性・副交感神経優位で持久力向上 |
| `breath.rhythmSync` | 呼吸リズム同期 | 歩数と呼吸を合わせる | 6 | 2 | `breath.nasal` + `neuro.rhythm` | 3:2 rhythmなど。横隔膜収縮と脚着地タイミング一致で効率UP |
| `breath.hypoxic` | 低酸素耐性 | 息を止めて動く | 6 | 3 | `breath.rhythmSync` + `endurance.ltRun` | 呼吸制限下運動。赤血球・ミトコンドリア適応。酸素運搬能力向上 |
| `breath.co2Tolerant` | CO2耐性拡張 | 高CO2環境での鎮静 | 6 | 4 | `breath.hypoxic` | 血液中CO2上昇に対する落ち着き維持。パニック抑制・潜水対応 |

### [7] 筋力・パワー（新規カテゴリ）

| ID | 名称 | subtitle | posX | posY | prerequisites | 概要 |
|----|------|----------|------|------|---------------|------|
| `strength.squatPattern` | 深蹲パターン | 股関節優位のしゃがみ | 7 | 0 | `hip.neutral` | 膝を前に出さず股関節後方移動。日常生活・全スポーツの基礎動作 |
| `strength.hingePattern` | ヒンジパターン | お尻を後ろに突き出す | 7 | 1 | `strength.squatPattern` + `hip.glute` | デッドリフト・ジャンプ・スプリントの基本。ハムストリング連動 |
| `strength.pushPattern` | プッシュパターン | 上肢で前方に押す | 7 | 2 | `scapula.depress` | プッシュアップ・ベンチプレス。スイミング・格闘・バスケに必須 |
| `strength.upperPull` | 引き上げパターン | 上肢で引き寄せる | 7 | 3 | `strength.pushPattern` + `scapula.independent` | 懸垂・ローイング。 climbing・水泳・柔道の引き技基盤 |
| `strength.explosive` | 爆発的パワー | 最大努力の瞬間発力 | 7 | 4 | `strength.hingePattern` + `ankle.elastic` | ジャンプ・スプリント・投擲の頂点。Plyometrics統合 |
| `strength.deceleration` | 減速制御 | 急停止の膝保護 | 7 | 5 | `strength.explosive` + `hip.adductor` | スプリント後の急停止・方向転換。ACL損傷予防 |

### [8] 持久力（新規カテゴリ）

| ID | 名称 | subtitle | posX | posY | prerequisites | 概要 |
|----|------|----------|------|------|---------------|------|
| `endurance.baseAerobic` | 基礎有酸素 | 30分会話しながら走る | 8 | 0 | `breath.diaphragm` | Zone2走行。脂肪燃焼・毛細血管増生・ミトコンドリア増加 |
| `endurance.ltRun` | 乳酸閾値走 | 会話できないが呻吟なし | 8 | 1 | `endurance.baseAerobic` + `breath.nasal` | LTペース維持。乳酸生成と除去のバランス点向上 |
| `endurance.interval` | インターバル耐性 | 短時間高負荷の反復 | 8 | 2 | `endurance.ltRun` | 400-800m反復。VO2Max向上・走行経済性改善 |
| `endurance.tempo` | テンポ走維持 | 競技ペースの長時間維持 | 8 | 3 | `endurance.ltRun` + `neuro.rhythm` | 目標ペースでの5-10km維持。レースペース感覚定着 |
| `endurance.longRun` | ロングラン | 90分超の連続走 | 8 | 4 | `endurance.baseAerobic` + `core.iap` | グリコーゲン枯渇耐性・精神力。マラソン・トライアスロン基盤 |
| `endurance.recoveryRun` | 回復走 | 翌日の軽め走行 | 8 | 5 | `endurance.baseAerobic` + `recovery.sleepQuality` | 血流促進・疲労物質除去。超回復の引き金 |

### [9] 柔軟性・可動域（新規カテゴリ）

| ID | 名称 | subtitle | posX | posY | prerequisites | 概要 |
|----|------|----------|------|------|---------------|------|
| `flexibility.hipHinge` | 股関節ヒンジ可動域 | 前傾しても背中は平ら | 9 | 0 | `hip.neutral` | 股関節屈曲90度以上を腰椎代償なしで実現。デッドリフト・スイング |
| `flexibility.ankleDorsiflex` | 足首背屈可動域 | 膝がつま先超える | 9 | 1 | `flexibility.hipHinge` + `ankle.dorsiflex` | 深いスクワット・下り坂・ジャンプ着地の膝前進基盤 |
| `flexibility.shoulderOverhead` | 肩関節頭上可動域 | 腕が耳に触れる | 9 | 2 | `scapula.overhead` | 肩屈曲180度＋肩甲骨上方回旋。スイム・バレー・野球投球 |
| `flexibility.thoracicMobility` | 胸椎可動域 | 仰向けで肘が床につく | 9 | 3 | `flexibility.shoulderOverhead` + `core.thoracicRotation` | 胸郭の拡張・回旋。呼吸効率・投球・体幹鞭打ち向上 |
| `flexibility.dynamicStretch` | 動的ストレッチ習慣 | 運動前の段階的伸展 | 9 | 4 | `flexibility.ankleDorsiflex` + `flexibility.hipHinge` | バルキー・レッグスイングなど。パフォーマンス即時向上と怪我防止 |
| `flexibility.staticRecovery` | 静的回復伸展 | 運動後・寝前の緩め | 9 | 5 | `flexibility.dynamicStretch` + `recovery.sleepQuality` | 筋膜リリース・神経筋緊張低下。翌日のパフォーマンス回復 |

### [10] 敏捷性・反応（新規カテゴリ）

| ID | 名称 | subtitle | posX | posY | prerequisites | 概要 |
|----|------|----------|------|------|---------------|------|
| `agility.ladderBasic` | ラダードリル基礎 | 1ステップ・2ステップ | 10 | 0 | `neuro.cross` + `foot.arch` | 足接地精度・リズム感の基礎。全スポーツのフットワーク土台 |
| `agility.carioca` | カリオカステップ | 対角交差の横移動 | 10 | 1 | `agility.ladderBasic` + `hip.internalRotation` | 股関節内旋外旋の連動。サッカー・バスケ・テニスの横動作 |
| `agility.cutStep` | カットステップ | 急停止→方向転換 | 10 | 2 | `agility.carioca` + `strength.deceleration` | スプリント中の90度方向転換。ACL予防＋実戦的突破 |
| `agility.visualReaction` | 視覚反応加速 | 色・数字に即反応 | 10 | 3 | `agility.ladderBasic` + `neuro.reactive` | 視覚情報→動作までのリアクションタイム短縮。守備・受け基盤 |
| `agility.auditoryReaction` | 聴覚反応加速 | 音に即反応スタート | 10 | 4 | `agility.visualReaction` | スタート音・コールへの反応。陸上・水泳・球技のスタート |
| `agility.gameDecision` | ゲーム判断速度 | 状況読み→最適動作選択 | 10 | 5 | `agility.visualReaction` + `neuro.dualTask` | 戦術的認知＋技術実行の融合。高次脳機能の競技応用 |

### [11] 回復・ケア（新規カテゴリ）

| ID | 名称 | subtitle | posX | posY | prerequisites | 概要 |
|----|------|----------|------|------|---------------|------|
| `recovery.sleepQuality` | 睡眠質7時間 | 深睡・REMの確保 | 11 | 0 | — | 回復・適応の最重要因子。成長ホルモン・記憶定着 |
| `recovery.hydration` | 水分・電解質管理 | 汗で失う分の補填 | 11 | 1 | `recovery.sleepQuality` | 運動前後の水分摂取。脱水によるパフォーマンス低下防止 |
| `recovery.nutritionTiming` | 栄養タイミング | 運動後30分のプロテイン | 11 | 2 | `recovery.hydration` + `endurance.baseAerobic` | 糖原再合成・タンパク質合成の時間窓活用。超回復最大化 |
| `recovery.softTissue` | 筋膜・軟組織ケア | フォームロール・ボール | 11 | 3 | `recovery.sleepQuality` + `flexibility.staticRecovery` | 筋膜リリース・トリガーポイント緩和。血流改善・可動域回復 |
| `recovery.loadManagement` | 負荷管理 | 急激な負荷増加を防ぐ | 11 | 4 | `recovery.nutritionTiming` + `endurance.recoveryRun` | 週間負荷10%ルール。オーバートレーニング・疲労骨折防止 |
| `recovery.mentalReset` | メンタルリセット | ストレスとの切り離し | 11 | 5 | `recovery.sleepQuality` + `breath.co2Tolerant` | 競技後の感情処理・次への切り替え。バーンアウト防止 |

---

## スキルレベル・XP設計

既存設計を維持：

| レベル | XP閾値 | 状態 |
|--------|--------|------|
| Lv0 (Novice) | 0 | 未習得（解放済み） |
| Lv1 (Aware) | 10 | 意識すれば実行できる |
| Lv2 (Practiced) | 30 | 集中すれば維持できる |
| Lv3 (Proficient) | 75 | 会話中でも維持できる |
| Lv4 (Integrated) | 150 | 疲労時も維持できる |
| Lv5 (Mastery) | 300 | 無意識に統合 |

**前提解放条件**: すべての前提スキルが Lv1 (Aware, XP>=10) 以上で解放

---

## クロスカテゴリ連携（重要な接続）

汎用ツリーの強みはカテゴリ間の前提連携にある。代表的な連携パス：

### 走力向上パス
```
foot.arch → foot.ballLoad → ankle.elastic
hip.neutral → hip.glute → hip.psoasKick
ankle.elastic + hip.psoasKick → strength.explosive
```

### 持久力向上パス
```
breath.diaphragm → breath.nasal → breath.rhythmSync
endurance.baseAerobic → endurance.ltRun → endurance.tempo
breath.rhythmSync + endurance.ltRun → endurance.longRun
```

### 怪我防止パス
```
foot.arch + hip.neutral → balance.singleLeg → balance.dynamic
hip.adductor + core.lateralStab → balance.landing
balance.landing + strength.explosive → strength.deceleration
```

### 回復・継続パス
```
recovery.sleepQuality → recovery.hydration → recovery.nutritionTiming
recovery.nutritionTiming + endurance.baseAerobic → endurance.recoveryRun
flexibility.dynamicStretch + recovery.softTissue → flexibility.staticRecovery
```

---

## UI・ビジュアライズ想定

- **Tree View**: 横12列 × 縦6段（7*140 → 12*120 で横幅拡張、またはスクロール）
- **List View**: カテゴリフィルタで12カテゴリ選択
- **Stats View**: カテゴリごとの習得率バー＋全体総合XP
- **接続線**: 前提スキル間のベジエ曲線。満たしていれば緑実線、未満なら灰色点線

---

## 次のステップ

1. 本設計を基に `SkillCatalog.swift` の `SkillCategory` enum を拡張
2. 新カテゴリ5つ（strength, endurance, flexibility, agility, recovery）を追加
3. 既存7カテゴリの既存スキルは保持、拡張スキルを追加
4. スポーツ別ツリー設計（別md）と統合して相互前提を設定
