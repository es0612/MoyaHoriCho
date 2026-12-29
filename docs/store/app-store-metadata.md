# もやほり帳: App Store に出す文と申告

- 作った日: 2026-12-28。2026-12-29 に夜間の改善（#8）に合わせて直した。状態: 2026-12-29 19:21 に 1.0 (2) を審査に提出し、「審査待ち」。App Store Connect（ASC）には、この文書のとおり入れて読み戻した
- 元にしたもの: main の cefc7e0 のコードと `docs/concept.md`。アプリ ID 6852594050、Bundle ID com.asapapalab.MoyaHoriCho
- ページの公開は 2026-12-28 に shinya がカードで OK。ASC への入力と審査への提出も、2026-12-29 に shinya がカードで OK。審査に通った後の公開は、別に OK をもらう
- 形は、さかいめ（es0612/Sakaime の `docs/store/`）にそろえた

## 1. 名前・サブタイトル・カテゴリ

| 項目 | 内容 | 字数（上限） |
| --- | --- | --- |
| 名前 | もやほり帳 - モヤモヤから価値観を掘る | 20（30） |
| サブタイトル | 引っかかりを1行、大事なことを1語で | 18（30） |
| 1 番目のカテゴリ | ライフスタイル | — |
| 2 番目のカテゴリ | 仕事効率化 | — |
| 価格 | 無料（広告・アプリ内課金なし） | — |
| 端末 | iPhone だけ（iOS 17 以上） | — |

ホーム画面の名前は「もやほり帳」のまま。「ヘルスケア／フィットネス」は選ばない。気分の記録やストレスの改善を目的にしていないため。

## 2. プロモーション用テキスト（170 字まで。今 97 字）

なんだかモヤモヤする。その引っかかりの下には、自分が大事にしていることが埋まっています。まず1行だけ残して、あとで「本当は、何が大事だった？」を1語で掘る。続けると、自分の言葉の地図ができます。

## 3. 説明文（4000 字まで。今 623 字）

提案が通らなかった。決まった理由を、誰も説明してくれなかった。
たいしたことではないのに、なぜか引っかかる。

そのモヤモヤの下には、自分が大事にしていることが埋まっているかもしれません。
もやほり帳は、モヤモヤを1行で残し、あとから1語で掘っていくアプリです。

【残す】
モヤっとしたら、何に引っかかったかを1行だけ。場面は「仕事」「家族」「自分」から選びます。その場で理由を考える必要はありません。

【掘る】
時間のあるときに、残したモヤモヤを1件ずつ開きます。聞かれるのは1つだけ。「本当は、何が大事だった？」。自分の言葉で、1語で答えます。

【地図】
掘った言葉が、回数の多い順に並びます。「納得感」が4回。押すと、元のモヤモヤを読み返せます。何度も出てくる言葉が、自分の大事にしていることの手がかりです。

【あとから直せる】
書いたことや掘った1語は、あとから直せます。消すこともできます。

【言葉は、ぜんぶ自分のもの】
価値観のリストから選ぶ形ではありません。AIがまとめたり、言い換えたりもしません。数えるのは、自分で書いた言葉だけです。

【知っておいてほしいこと】
・カウンセリングや診断の代わりになるものではありません
・似た言葉（「納得」と「納得感」など）は、別の言葉として数えます
・通知は出しません
・通信はしません。書いたことはiPhoneの中だけに残ります
・広告、アプリ内課金、アカウント登録はありません

## 4. キーワード（100 字まで、カンマ区切り。今 89 字）

自己分析,自己理解,もやもや,日記,ジャーナリング,内省,言語化,気づき,振り返り,メモ,悩み,本音,自分軸,キャリア,転職,仕事,人間関係,記録,ノート,思考,整理,書く,強み

## 5. スクリーンショット（2026-12-29 に撮った）

`docs/store/screenshots/` にある。iPhone 6.9 インチ（1320x2868）の 4 枚。`screenshots` ワークフローが GitHub の Mac で本物の画面を撮り、一言を付けてコミットする（撮影だけに使うアプリは `app/StoreShots/`、設定は `app/screenshots.yml`。配信するアプリには入らない）。名前や記録は架空の見本。画面を変えた版を出す前に撮り直す。

| 順 | 一言 | 画面 |
| --- | --- | --- |
| 1 | モヤっとしたら、1行だけ | 残す |
| 2 | 本当は、何が大事だった？ | 掘る |
| 3 | 自分の言葉の、価値観の地図 | 地図 |
| 4 | 押すと、元のモヤモヤが読める | 地図（1 つ開いたところ） |

## 6. 夜間の改善に合わせて直した所（2026-12-29）

| イシュー | 直した所 |
| --- | --- |
| #8 1 語を直す・掘る前に戻す・消す | 説明文に「あとから直せます。消すこともできます」を足した。ページの使い方とよくある質問、ポリシーの 1、審査メモ |

## 7. 年齢区分の質問の答え

暴力・性的な内容・ギャンブル・Web の自由な閲覧・ユーザー同士のやりとり・位置情報の共有・広告・課金は、どれも「なし／いいえ」。「健康やウェルネスの話題」も「いいえ」。Apple の説明は「セルフケアや生活習慣の勧めを提供する内容」で、このアプリは自分で書いた言葉を数えるだけで、助言は出さない。書いたことは端末の中だけで、ほかの人には公開されない。見込みは 4+。[Apple の年齢区分の説明](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions/)（2026-12-28 に確認）

ここに書いていない質問（年齢確認の仕組み・下品な言葉・恐怖・出会い系・医療の情報・コンテストなど）も、すべて「なし／いいえ」で答えた（2026-12-29 shinya がカードで決定）。結果は 4+。

## 8. App のプライバシー

「データを収集していない」。通信も計測も外部の SDK も無い。`app/Resources/PrivacyInfo.xcprivacy` とも合う。

## 9. URL（2026-12-29 に公開）

| 項目 | URL |
| --- | --- |
| サポート | https://es0612.github.io/MoyaHoriCho/ |
| プライバシーポリシー | https://es0612.github.io/MoyaHoriCho/privacy-policy.html |

元のファイルは `docs/store/site/`。公開しているのは `gh-pages` ブランチに置いた同じ中身。直すときは、両方をそろえる。

## 10. 配信の設定（さかいめにそろえた）

| 項目 | 内容 |
| --- | --- |
| 配信する国 | 中国本土を外した全部（画面は日本語だけ） |
| 公開のしかた | 審査に通った後、手動で公開 |
| 第三者のコンテンツ | 含まない |
| 著作権 | 2026 AsaPapaLab |
| サインイン | 不要 |
| Mac・Vision Pro での配信 | しない |
| 版 | 1.0 (2)（main の 775263a） |

## 11. 決めたことと、残っていること

- 最初の版は無料で、課金は入れなかった（今のコードに課金が無いため）。`docs/concept.md` の「売り方（仮）」の買い切りは、出した後に決める。仮の案の「無料は掘るのが月 4 件まで」を後から入れると、先に使い始めた人は使える量が減る。

## 12. 審査のためのメモ

最初から使い方を入れ、実機の画面収録（2 分 3 秒、iPhone 16 Pro・iOS 27.3.1）も付けた。収録は、提出したビルドと同じコードから作った撮影用の版で撮り、審査メモの最後に英語でそう書いた。

> Moyahori-cho (もやほり帳, "digging into what bothers you") is a private journal. Users write one line about something that bothered them, and later answer one question about it with a single word. The app counts those words so users can see what matters to them. No sign-in or setup is needed.
>
> How to use:
> 1. On the first tab "残す" (leave a note), type one line, choose a scene (仕事 work, 家族 family, or 自分 myself), and tap "残す". Add two or three notes this way.
> 2. Open the second tab "掘る" (dig). One note is shown with the question "本当は、何が大事だった？" (what really mattered to you?). Type one word, for example "納得感", and tap "掘った" (dug). "別のにする" shows another note when there is more than one.
> 3. Open the third tab "地図" (map). The words are listed by how often they were used. Tap a word to see the original notes. Tap a note to correct its word, return it to "掘る", or delete it.
>
> The app does not provide counseling, medical, or wellness advice, and does not analyze or interpret what the user writes. It only counts identical words.
>
> Privacy: The app makes no network connections. Everything the user writes stays on the device.
>
> External services: None. The app uses only Apple frameworks (SwiftUI and SwiftData). There are no third-party SDKs, servers, analytics, ads, in-app purchases, or AI services. The app works the same in every region, and its interface is in Japanese.
