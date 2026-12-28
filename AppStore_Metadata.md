# Zayping — App Store 提出メタデータ

対象: **macOS アプリ**（iOS ターゲットなし）  
Bundle ID: `com.zayping.app`  
バージョン: `1.0.1`（ビルド `3`）  
カテゴリ: ゲーム / 単語ゲーム（`public.app-category.word-games`）  
価格: 無料（広告なし・アプリ内課金なし）  
対応: macOS 14.0 以降  
言語: 日本語（メタデータは日本語を主、英語を補助）

---

## 日本語（メイン）

### 名前（30文字以内）
Zayping 雑学タイピング

### サブタイトル（30文字以内）
打って集める、雑学図鑑。

### キーワード（100文字以内・カンマ区切り）
タイピング,雑学,図鑑,ローマ字,復習,学習,クイズ,漢字,ふりがな,Mac

### プロモーションテキスト（170文字以内）
雑学の一文をローマ字で打ち切ると、カードになって図鑑に入ります。集めたカードは間隔をあけて復習。日本語入力のままでも打てる、Mac向けの雑学タイピングです。

### 説明
Zaypingは、雑学を「打って集める」Mac向けの図鑑です。

画面に出た雑学の一文をローマ字で打ち切ると、その雑学が1枚のカードになって図鑑に入ります。カードは動物・科学・歴史・食べ物・人体・宇宙・言葉・そのほかの雑学の8分野、全48枚。まだ持っていないカードは「？」で伏せられています。

■ 遊び方
・1回10問。3秒のカウントダウンのあと、雑学の文が続けて出ます。
・まだ持っていないカードが優先して出ます。
・最後まで打ち切った雑学だけが、カードになります。
・漢字にはふりがながつき、次に押すキーは画面のガイドで分かります。
・「し」は shi でも si でも進みます。日本語入力がオンのままでも、英字キーをそのまま打てます。
・「ん」は nn、長音は -（ハイフン）です。

■ 図鑑と復習
・カードでは解説と出典を読めます。
・「へぇ」を3段階で付けたり、お気に入りに入れたりできます。
・集めた雑学は、1日、3日、7日、14日、30日と間隔をあけて、復習としてもう一度出ます。

■ 練習と記録
・かんたん（300秒）、ふつう（180秒）、むずかしい（120秒）。
・「じっくり練習」なら時間無制限。
・苦手キーの重点練習、ベストスコア、正確さ、WPMを記録します。
・効果音、触覚フィードバック、キーボードガイド、プレイ中の解説を切り替えられます。

アカウント登録、広告、アプリ内購入はありません。図鑑・成績・設定は、このMacの中だけに保存されます。

### サポートURL
https://www.givetex.org/apps/zayping/support/

### マーケティングURL
https://www.givetex.org/apps/zayping/

### プライバシーポリシーURL
https://www.givetex.org/apps/zayping/privacy/

### 著作権
© 2026 Fumiaki Mogi. All rights reserved.

---

## English（補助）

### Name
Zayping Trivia Typing

### Subtitle
Type trivia. Collect the cards.

### Keywords
typing,trivia,romaji,review,quiz,japanese,cards,practice,keyboard,mac

### Promotional Text
Type each trivia sentence in romaji to collect a card. Review cards with spaced repetition. A Mac typing game that works even while Japanese IME is on.

### Description
Zayping is a Mac trivia collection you fill by typing.

Finish a trivia sentence in romaji and it becomes a card in your collection. There are 48 cards across animals, science, history, food, the human body, space, language, and general trivia. Uncollected cards stay hidden as “?”.

How to play
- Each session is 10 questions, after a 3-second countdown.
- Uncollected cards appear first.
- Only sentences you finish become cards.
- Kanji shows furigana, and the next key is highlighted.
- Shi can be typed as shi or si. You can type romaji even if Japanese IME is on.
- ん is nn. Long vowels use - (hyphen).

Collection and review
- Open a card to read the explanation and source.
- Rate how surprising it was, or mark it as a favorite.
- Collected cards return for review after 1, 3, 7, 14, and 30 days.

Practice and records
- Easy (300s), Normal (180s), Hard (120s). Unlimited practice is available.
- Weak-key practice, best scores, accuracy, and WPM are saved on this Mac.
- Sound, haptic feedback, keyboard guide, and in-play explanations can be toggled.

No account, ads, or in-app purchases. Collection, scores, and settings stay on this Mac.

### Support URL
https://www.givetex.org/apps/zayping/support/

### Privacy Policy URL
https://www.givetex.org/apps/zayping/privacy/

---

## App Privacy チェックリスト（App Store Connect）

| 項目 | 回答 |
| --- | --- |
| データの収集 | いいえ。トラッキングなし |
| トラッキング | なし（ATT なし、IDFA なし） |
| アカウント | なし |
| 広告 | なし（AdMob / SKAdNetwork 未使用） |
| アプリ内課金 | なし |
| 分析 / クラッシュ SDK | なし |
| 第三者へのデータ提供 | なし |
| 位置情報・連絡先・写真・カメラ・マイク | 使用しない |
| 端末内保存 | UserDefaults のみ（図鑑、評価、お気に入り、ベストスコア、苦手キー、設定） |
| Required Reason API | UserDefaults（理由 `CA92.1`） |
| 暗号化 | `ITSAppUsesNonExemptEncryption = NO`（独自暗号化なし） |
| プライバシーマニフェスト | `Zayping/PrivacyInfo.xcprivacy` |

App Store Connect の「App のプライバシー」では **「データを収集していません」** を選択してください。

---

## 審査メモ（App Review Notes）

```
Zayping is a macOS trivia typing game. No login is required.

How to review:
1. Launch the app. The home screen shows the collection and a Start button.
2. Press Space, or click “新しい雑学を集める”.
3. After the 3-second countdown, type the romaji for the Japanese sentence. Japanese IME can stay on; letter keys are read directly.
4. ん = nn, long vowels = hyphen (-). “し” accepts shi or si.
5. Esc pauses and resumes. Finish all 10 sentences to see results and newly collected cards.
6. Open 図鑑 to read explanations, sources, ratings, and favorites.
7. Support: https://www.givetex.org/apps/zayping/support/
8. Privacy: https://www.givetex.org/apps/zayping/privacy/

The app does not use ads, tracking, accounts, or network APIs for gameplay. External links open in the default browser. All progress is stored locally with UserDefaults.
```

---

## 広告 / ATT / SKAdNetwork

- AdMob: **未使用**
- ATT（App Tracking Transparency）: **未使用**
- SKAdNetworkItems: **なし**
- テスト広告 ID: **なし**（Mac で差し替える広告 ID はありません）

---

## スクリーンショット案（Mac）

1. ホーム：図鑑の進捗と「新しい雑学を集める」
2. プレイ中：ふりがな、文字セル、次のキー、コンボ
3. 図鑑：収集カードと「？」の未収集カード
4. カード詳細：解説・出典・へぇ評価
5. 結果画面：ランク、新カード、WPM / 正確率

推奨サイズ: 1280×800 または 1440×900、最大 2880×1800。

---

## Mac / Xcode で残る作業

この Linux 環境では Xcode ビルドと実機確認ができません。Mac で次を実施してください。

1. `Zayping.xcodeproj` を Xcode で開く
2. Signing & Capabilities で Team `7R927F3U4V` と Bundle ID `com.zayping.app` を確認
3. `Tests/run.sh` を実行し、回帰テストが PASS することを確認
4. 実機で確認する項目
   - ホーム → カウントダウン → 10問プレイ → 結果 → 図鑑
   - 正解時のセル拡大、ミス時のシェイク、コンボ表示
   - 効果音 / 触覚 / キーボードガイド / 解説の切替が再起動後も残ること
   - 図鑑の評価・お気に入り・復習が再起動後も残ること
   - サポート / プライバシー / 出典リンクがブラウザで開くこと
   - App Icon が Dock と About で新しい稲妻キーキャップになっていること
5. Product > Archive から Mac App Store 用にアップロード
6. App Store Connect に本ファイルの日本語メタデータ、サポート URL、プライバシー URL、審査メモを貼る
7. スクリーンショットを Mac で撮影して登録する
8. 輸出コンプライアンスは「暗号化なし」（`ITSAppUsesNonExemptEncryption = NO`）
