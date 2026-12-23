# Changelog

すべての主要な変更をこのファイルに記録する。形式は [Keep a Changelog](https://keepachangelog.com/ja/1.1.0/)、バージョニングは [Semantic Versioning](https://semver.org/lang/ja/) に準拠する。

## [1.10.0] - 2026-12-24

「正典」「SSoT」と呼ぶだけでは、どちらを直すか・もう片方へどう反映するか・食い違ったらどう扱うかが決まらない。
その三つを書かせる決まりを、書く側（dev-rules）と診断する側（`/refactor`）に足した。考え方は
[なぜ正本という表現は好ましくないか](https://zenn.dev/nuits_jp/articles/2026-12-24-why-avoid-shohon)（nuits_jp さん）から。

### Added

- dev-rules の General Principles に「『正典』で止めず、関係を書く」。語を禁じる決まりではなく、所在を指すだけの
  「詳細は X」には要らない
- `/refactor` の観点 1（SSoT）に二項目。宣言が扱いまで言っているかと、要件と設計のように中身の違う文書を
  正典と複製の関係で呼んでいないかを見る

## [1.9.3] - 2026-12-22

### Changed

- dev-rules の「短く、正確に書く」（KISS）の対象を、コードだけに絞った。文章にも効く範囲の無い簡潔化の指示は、
  元から簡潔に書く Opus 5.6 では利が小さく、文章を読みにくくすることがある
  （[Opus 5.6 のプロンプトガイド](https://platform.claude.com/docs/ja/build-with-claude/prompt-engineering/prompting-claude-opus-5-6)）

## [1.9.2] - 2026-12-11

### Changed

- README を実体に合わせた：`TodoWrite` を宣言するコマンドの一覧に `/refactor` を足し、構成図に `pyproject.toml` を足した

## [1.9.1] - 2026-12-01

### Fixed

- `scripts/watchdog.sh` が自分で終わるようになった。寿命（第 4 引数、既定 1740 秒＝Monitor の上限 30 分の内側）が
  尽きたら `ENDED` を 1 行出して exit する。Windows の Git Bash では Monitor の時間切れも TaskStop も bash の木を
  止めず、30 分ごとに張り直した 13 時間で見張りが 26 組残り、それぞれが大きな作業木を毎分走査し続けていた
- 1 回の走査が interval より長ければ `SLOW_SCAN` を 1 回だけ出す（見張る dir を worker が書く所に絞る合図）
- 閾値・間隔・寿命が整数の秒でなければ、名前と値を示して exit 2 で止める（unset と空は既定のまま）

### Changed

- `/outsource` Phase 3b：見張る dir は worker が書く所だけにする。Monitor の `timeout_ms` は上限の 1800000 で張り、
  `ENDED` が出たら張り直す（Monitor に無い `persistent: true` の記述を外した）

## [1.9.0] - 2026-11-12

### Changed

- `/refactor` は公開するリポジトリの `cc-defer:` の印を開発の痕跡として扱う（観点 11）。印は規範を知らない読み手には
  意味を持たないので、天井と昇格トリガーは普通の語で残し、仮置きを書き直す時も印を付けない（観点 2）。報告の
  「残したもの」は、印の有無によらず、コードに刻んだ先送りと呼ぶ。dev-rules は変えない：開発の間に書いた印は
  公開リポにも残ってよく、`/refactor` が入った時に初めて手を入れる

## [1.8.0] - 2026-11-08

### Added

- dev-rules の General Principles に「設定値は一か所で厳密に読む」— 環境変数や設定の値は共通の parser を通し、
  unset と空は既定のまま、正しい値は意味を保ち、それ以外は名前・渡された値・受ける形を示して起動の時点で止める。
  直に読む箇所が新しく増えたら機械検査で止める。上流の TensorFold では、使う場所で直に読む読み手が三十ほど、
  打ち間違いを黙って既定値や反対の状態に読んでいた（[#2370](https://github.com/ashhart/TensorFold/issues/2370)）。
  この形は、その持ち主が [#2487](https://github.com/ashhart/TensorFold/issues/2487) で規則として認めた物

## [1.7.1] - 2026-10-04

`/refactor` の初回実走（EmailingEssay v1.5.1）で、文言どおりには進めなかった三箇所を明文化した。

### Changed

- Phase 5 の安全網 — 仕様どおりのテストが現状で落ちたとき、原因が振る舞いなら区分 E として報告し、原因が
  承認済みの B 単位の対象（依存の向き・配置などの構造）なら、そのテストを単位の安全網として赤のまま入れ、
  変更で緑にする。従来の文言では、domain の import を検査する層テストが区分 E になり、承認済みの依存修正を
  実施できなかった
- Phase 2 のベースライン — CI が `continue-on-error` などで合否に使っていない検査器の赤では止めず、
  指摘件数を既知の赤として記録して「増やしていない」ことを完了時の基準にする（実走では markdownlint が
  242 件の赤で、CI は green だった）
- Phase 4 の計画 — 所見が多いときの第一便の絞り方。テストや検査器で振る舞いを固定したまま進められる単位を
  先に出し、クォート・パス解決・外部サービスなど実行環境の挙動に触れる統合は先送りにして「残したもの」で
  報告する。件数の閾値は根拠が無いので置かない

### Added

- 構造テスト 3 件 — 上の三つの契約（構造の赤と振る舞いの赤の区別・合否を決めない検査器・第一便の絞り方）

## [1.7.0] - 2026-10-03

### Added

- `commands/refactor.md`（`/ConsiderateCoder:refactor`）— 観測可能な振る舞いを変えずにコードと文書を診断し、
  裁可を経て一単位ずつ整えるコマンド。手順は着手前の確認 → ベースライン（赤なら着手しない）→ 診断 →
  計画と裁可 → 実施 → 検証と報告の 6 段。観点は SSoT・腐敗・矛盾・リンク・構造化と簡潔化・責務・粒度・
  テストの 8 つに、外部契約・モデルに届く文・公開境界を加えた。所見は A 機械的／B 構造的／C モデルに届く文／
  D 外部契約・不可逆／E 振る舞いの変更に区分し、C・D は変更前後を示して一件ずつ承認を取り、E は混ぜずに
  報告へ回す。安全網は変更より先に張り、追加したテストは一度失敗させて検出力を確かめる
- 文書だけの対象でも回る — 文書の振る舞いを「書かれている事実と手順」と定め、実体に合わせて直すのは範囲内、
  方針そのものを変えるのは振る舞いの変更とした。検査器もテストの置き場も無い文書集では、リンク・アンカー・
  構成図の確認をベースラインに、変更前後の差分の検分を安全網にする。文書に特有の腐敗として、構成図と実体の
  ずれ（双方向）と、今は通らないコード例・コマンド例を観点に入れた
- `allowed-tools` に Bash を載せない — この欄は列挙したツールの事前承認であって制限ではないため、載せると
  無制限のシェルを確認なしで許すことになる。テストランナーと git は利用者の権限設定のもとで呼ばれる
- 構造テスト 16 件 — refactor.md の契約（dev-rules の参照・引数なしの既定・振る舞いの定義・文書にとっての
  振る舞い・文書だけの対象のベースラインと安全網・文書に特有の腐敗・description が文書を名指すこと・赤い
  ベースラインで止まる・観点の見出し・安全網・削らない床・モデルに届く文の承認・改名の後始末・Bash を事前承認しない）、
  README の収録物一覧が commands / agents / skills の全実体を載せていること、plugin.json の description が
  全コマンドを名指していること。既存の command 横断テスト（frontmatter・`${CLAUDE_PLUGIN_ROOT}` 参照・
  旧ファイル名・fork 禁止・禁止語）も refactor.md へ広げた

### Changed

- plugin.json / marketplace の description に `/refactor` を追加
- README に §8「/refactor リファレンス」と FAQ（`skills/` でなく `commands/` に置く理由）を足し、
  以降の節番号を一つずつ繰り下げた

## [1.6.2] - 2026-09-05

### Changed

- `skills/ops-rules/SKILL.md` のパススコープ（`paths` frontmatter、11 パターン）を外し、本文冒頭に
  「適用条件」節（デプロイ・インフラ／外部サービス連携／秘匿値／ユーザーデータ／課金・レートの
  五類型、変更の性質で判定）を置いた。パススコープは Read ツール起点でしか発火せず、auto mode の
  Bash 優先指示（cat / sed で読む）の下では一度も効かないことが 2026-09-05 に判明した
  （kawasin73 氏の報告を手元のバイナリで裏取り）。加えて、OAuth 認可や API クライアントのような
  アプリケーションコードはもともとパターンの網に無かった。`.claude/rules/` 経由の常時ロードでは
  dev-rules と同様に毎セッション乗る（本文 4.6 KB）
- 同ファイルに `[ops-rules applied]` の Compliance Marker を追加（dev-rules と同型の観測点）
- README の FAQ「メイン会話にも常時ロードできるか」を上記に合わせて更新

## [1.6.1] - 2026-09-04

### Changed

- prompt-audit（2026-09-03、対象モデル Fable 5.1）の所見を commands / agents に適用。挙動に効くのは
  `/dig` の二点——完了の門を「全チェックが付くまで戻れ」から収束基準（新しい決定が出なくなったら止まり、
  未達の基準は理由を添えて明示する）へ（W1a-F08）、通知システムの gold example と末尾の再掲壁を除去
  （W1a-F02 / F03。multiSelect の既定と TodoWrite の進捗追跡は本文へ移設）
- `agents/orchestrator.md` の死んだ版数条件（CLI v2.1.217–218 の既定 1）を落とし、環境変数の候補だけ残す（W1a-F05）
- `agents/worker.md` の `model: opus` に配役の理由行（手数型 Opus、判断は親に残す＝意図的 pin）を添える（W1a-F04）
- `commands/plan-sdd.md` の接続設問の二重記述・近似重複・dev-rules 再掲 3 行を畳む（W1a-F09 / F12 / F13）。
  回帰テストの検出語を「必ず最後」にも広げた

## [1.6.0] - 2026-08-25

### Added

- `pyproject.toml`（新設）— `[tool.ruff]` / `[tool.mypy]` / `[tool.pytest.ini_options]`。**`[project]` /
  `[build-system]` は置かない**（本プラグインの実体は skills/ と commands/ の Markdown で、Python は
  tests/ の 4 本だけ。設定を読む場所としてのみ要る）。規約はワークスペースの**和集合**（同日確定）——
  ruff の select 10 集合 ＋ mypy strict
- CI に `lint-consideratecoder` / `type-check-consideratecoder` ジョブ。**方法論を配る側が自分の
  検証コードを検めていないのは筋が通らない**

### Fixed

- **`re.search(...).group(1)` が None 参照になりうる箇所を 1 件**（`test_stage2_usecase.py`）。
  match を束ねて `assert` を挟み、「orchestrator の frontmatter に `tools:` 行が在ること」という
  テストの意図をコードに書いた。mypy strict の `union-attr` が検出

### Changed

- lint 2 件（`E741`: `l` → `line`）、mypy strict 57 → 0（35 件は `-> None` の付与、ヘルパー 4 本の
  型付けで `no-untyped-call` 17 件が連鎖で解消）、`ruff format` を適用（4 files）
- テストは **35 passed で作業前後同一**

---

## [1.5.2] - 2026-08-20

### Added

- **README に動作要件「進捗表ツールの有効化」** — Claude Code v2.1.233 で Todo/task-tracking ツール群（`TodoWrite`、`TaskCreate`/`Get`/`Update`/`List`）が新しい世代のモデル（Opus 4.8 / Sonnet 5 / Fable 5 / Mythos 5 および以降）で既定無効に変更されたため、`/plan-sdd`・`/outsource`・`/dig` と orchestrator が frontmatter で宣言する進捗表ツールが解決しない組み合わせが生じる。有効・無効は CLI とモデルの**両方**で決まるので二軸の表で示し、`CLAUDE_CODE_ENABLE_TODO_TOOLS=1` による有効化手順と、無効のまま運用した場合に失われるもの（進捗表の描画／orchestrator の stall 再開耐性がファイル物証の片肺になること）を明記した。既存の「ネスト生成の許可」と同種の、harness 側のゲートに由来する動作要件である

### Fixed

- **欠落していた `## [1.5.0]` と `## [1.4.0]` の見出しを復元** — 両リリースの `### Added` ブロックが直上の版の見出しに吸収され、`## [1.5.1]` の下に 3 つの `### Added` が並ぶ状態になっていた（1.4.0 の見出しは 1.5.0 リリース時点で既に失われており、欠落は 2 リリース分にわたっていた）。見出し行はプラグインキャッシュに残る各版の CHANGELOG から転記した。本文の追加・改変はなく、ブロックの帰属を元の版へ戻しただけである

## [1.5.1] - 2026-08-08

### Added

- **dev-rules に「先送りは grep 可能に刻む」** — 意図的な仮置き・簡易実装に、天井（何で妥協したか）と昇格トリガー（何が起きたら本実装へ進むか）の二成分を `cc-defer:` コメントとして必須化。散文の「仮置き明示」を機械可読へ格上げし、検収レポートが閉じた後もコード内で負債の意図が生存する（回収は `grep -rn "cc-defer:"` の決定論で足り、収穫コマンドは必要が立ってから）。トリガーの無い先送りは回収の機会を失って腐るため、二成分を規約とする
- **解の探索梯子③にプラットフォーム固有機能を併合** — 「③標準ライブラリ・プラットフォーム固有機能（DB 制約をアプリコードより、CSS を JS より）」。実行環境が既製で持つ力は標準ライブラリと同格の「書かずに済む段」であり、この欠段がフロントエンド・DB 作業での過剰実装の入口だった。③への併合で段数は据え置き、梯子の認知負荷を増やさない

## [1.5.0] - 2026-08-08

### Added

- **dev-rules に Deletion Test（YAGNI の出口側の操作形）** — 成果物の各要素に「これを削っても完了条件の証明は成立するか？」と問い、成立するなら削る検品規則。YAGNI が入口（作る前）の審査であるのに対し、こちらは出口（作った後）の検品で、KISS の「削れる語を削る」をコード成果物へ拡張する。ただし入力検証・エラー処理・セキュリティ対策は削る対象にしない（動くだけの近道は簡潔ではなく未完成）——簡潔化圧が品質の床を抜かないための明示的な下限
- **dev-rules に「根拠なき数値を発明しない」** — タイムアウト・リトライ回数・閾値・上限は出所（依頼元の指定・仕様・実測・プラットフォーム制約）を言える値だけを書く。LLM は尤もらしい数値を無から埋める傾向があり、発明された数値は「なぜこの値か」に誰も答えられない負債として残る。仮置きが避けられない場合は仮置きである旨と選定理由の明示を義務付ける
- **dev-rules の Understand に解の探索梯子** — 書き始める前に ①そもそも書かずに済むか → ②既存コードの再利用 → ③標準ライブラリ → ④導入済みの依存 → ⑤最小の新規実装 の順で解を探す。梯子を一段下りるごとに「その段で済まない理由」を一つ要求し、「まず書く」への既定の傾きを「まず探す」へ反転する
- **worker 報告に完了状態語彙（COMPLETED / PARTIAL / BLOCKED / RETURNED）** — 報告冒頭の一語宣言を規格化し、3-Strike の STOP・中断・検証未了を COMPLETED と書くことを禁じる（止まったことと終わったことは別の状態）。orchestrator 側もブリーフ規格（報告形式の指定に状態宣言を含める）とレビュー規律（状態宣言と物証の整合検分、COMPLETED 以外を完了として集計しない）で同じ語彙を使う——片側だけの語彙は散文報告へ静かに退化するため、両面の対称を構造テストで担保
- **worker に発見の黙過禁止** — スコープ外で気づいた問題は手を出さない代わりに必ず報告へ記載する。発見して黙ることは、検分する側には「問題なし」と映る——手を出さない規律と黙らない規律は別の規律であり、前者だけでは発見が消える

## [1.4.0] - 2026-07-30

### Added

- **検収レポートに二次計画セクション（`{{NEXT_PLAN}}`）** — `/outsource` Phase 5 が、検収で得た所感（差し戻し・保留の上申／クイズが問うたリスク／元計画の Non-goals／物証で観測した技術負債）から次サイクルの意図を plan-sdd の 4 フィールド（Goal / Constraints / Non-goals / Acceptance）で合成し、**コピペ可能な `/ConsiderateCoder:plan-sdd <意図>` ブロック**としてレポート末尾（理解度クイズの後）へ描画する。新規調査は行わず、材料は Phase 4/5 の既存情報に限る。器（テンプレート）は決定論のまま、追加はプレースホルダ 1 個で既存 7 個は非破壊
- **収束宣言と default-to-convergence** — 材料が Acceptance に有意差を生む改善候補を構成しない場合は「**二次計画なし（収束）**」＋理由一行を正規の出力とし、「品質を極限まで高める」のような漸近的ゴールの生成を禁じる。さらに改善提案と収束の判断が拮抗した場合は**収束に倒す**（LLM の加算バイアスに対する傾き。二次計画は毎回の成果物ではなく「出さないことが既定の、例外としての提案」）。性向依存の規則ゆえ、規則文の存在自体を構造テストの近接検査で担保する
- **理解度ゲート付きの裁可接続** — communicator は生成した二次計画で plan-sdd を**自発的に起動しない**。レポート生成の後、二次計画がある場合のみ、二次計画の根拠（どの検収所感が材料か・なぜ収束でないか・Non-goals の境界）を問うテスト設問 2-3 問を `AskUserQuestion` で出し、**全問正解の場合のみ**接続設問（1 問・推奨マークなし）へ進み、承認時だけ `Skill` ツールで `ConsiderateCoder:plan-sdd` を起動する。不正解があれば正答を開示せずレポートの再読を提案して終了、収束時はゲートごと発火しない（「上申事項ゼロなら問わない」と同じ条件付き非対称）。ゲート不合格・保留・却下のいずれでもコピペブロックが残るため手動実行は常に可能——ゲートは主権の制限ではなく、便利な経路にだけ理解の確認を求める摩擦の再配置である。これにより SDD 計画 → 三層委任 → 検収 → 二次計画 → SDD 計画 の**環の全ての縫い目に人間の裁可が常設**される

## [1.3.0] - 2026-07-29

### Added

- **plan-sdd に裁可・接続フェーズ（Phase 7）** — 計画の報告を散文で置いて自由文の応答を待つのをやめ、`AskUserQuestion` で裁可を仰ぐ。計画中の判断分岐を 1 分岐 1 設問に変換して先に置き、**最後の設問として「この計画で `/outsource` による実装に進むか」を必ず問う**（判断分岐がゼロでも常設——「過剰な質問の禁止」の唯一の例外）。承認時は `Skill` ツールで `ConsiderateCoder:outsource` を起動し、計画 → 実装をセッションを跨がずに接続する。harness に拒否された場合のフォールバックは「`/ConsiderateCoder:outsource` の手動実行を一行で案内して終了」の一段のみ——`outsource.md` を Read しての代行は重複実行と SSoT 侵食を招くため禁じる
- **outsource に上申裁可フェーズ（Phase 4 末尾、レポート生成前）** — 検収で残った上申事項を `AskUserQuestion` で一件ずつ裁可に回す（**1 設問 1 上申**、`multiSelect` は使わない——裁可は個別判断でありまとめ承認にしない）。plan-sdd の接続設問と違い**上申事項がゼロなら発火しない**条件付き（過剰な質問の禁止との整合）。裁可結果は Phase 5 レポートの `{{ESCALATIONS}}` へ `✅ 承認済み` / `↩️ 差し戻し` のステータス付きで記録し、差し戻された上申は「物証ベースの現状＋残作業」の新しいブリーフで orchestrator を同期起動し直す。器（HTML テンプレート）は「器は決定論・中身は判断」の既存設計どおり変更しない

## [1.2.4] - 2026-07-26

### Fixed

- **watchdog.sh の find 除外を `-not -path` から `-prune` へ** — `-not -path` は出力から落とすだけで node_modules への降下自体は止めないため、TypeScript リポを含む監視では find 一周が interval を超えて詰まり、watchdog が沈黙検知の用をなさなかった。マルチリポ CI 導入の実戦で顕在化（同一 5 リポで -not-path 版 60 秒超タイムアウト → -prune 版 約 2 秒）

### Added

- **watchdog.sh の複数ディレクトリ対応** — 第一引数をカンマ区切りで複数受け付ける（`watchdog.sh <dir>[,<dir>...]`）。マルチリポ委任では作業が複数リポに散り、単一 dir 監視では Stage の進行とともに監視対象がずれるため。既存の単一 dir 呼び出しは後方互換。outsource.md Phase 3b の使用例も追従

## [1.2.3] - 2026-07-25

### Changed

- **worker の既定を `model: sonnet` / `effort: max` から `model: opus` / `effort: high` へ** — フラッグシップ世代の性能向上と、廉価モデル側の特別価格期間の終了により、「実働は廉価な器で数を打つ」という前提が成り立たなくなった。器は落とさず、思考量で役割差をつける配分へ切り替える。effort が `max` でなく `high` 起点なのは、effort を上げるほどタスク外の変更（スコープ膨張）が増える傾向が実測されており、実装を担う層では dev-rules の YAGNI と正面から衝突するため
- **orchestrator の既定 effort を `medium` から `high`（API 既定と同値）へ** — `model: inherit` で器を継ぐ以上、どの世代が采配に回るかは事前に定まらない。基準線を明示して、器の当たり外れや環境側の設定に采配の質を左右されないようにする
- **README §8「モデル配分チューニング指針」を改稿** — 設計思想を「最も高い器が采配し、廉価な器が全力で手を動かす」から「三層とも器は落とさず、effort で判断の層だけ上へ振る」へ。配分根拠は `xhigh` 以上が思考を無効化できない領域であること——常時思考が効くのは書かない層、書く層では effort を上げるほどスコープが膨らむ。orchestrator の `effort:` 既定も指針へ明示（frontmatter との突き合わせ漏れの解消）。§3 の利点も「適材適所のモデル配分によるトークンコスト最適化」から「役割に応じた器と effort の配分」へ追従

## [1.2.2] - 2026-07-25

### Added

- **dev-rules の General Principles に KISS** — 「短く、正確に書く」（同じ内容ならより短い表現を採る／削れる語を削り、意味が落ちる手前で止める）を YAGNI の直後に追加。YAGNI が機能の範囲、外科的変更がファイルの範囲を押さえる一方、「同じ内容をどう書くか」の軸だけが空いていた。`Decision Priority` の `Simplicity`（4位＝競合時の順位）は不変

### Fixed

- **ネスト生成の動作要件を CLI バージョン条件付きへ訂正（v2.1.219 追従）** — 生成深さ上限の既定値（`CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH` 未設定・配信値なし時のフォールバック）が v2.1.219 で 1 → 3 に変わり、`/outsource` は環境変数なしで動くようになった（実機バイナリ 2.1.217 / 2.1.219 の差分で確認）。v1.2.1 で入れた「v2.1.217 以降は必須」の記述が偽になったため、README §4 をバージョン別の表へ、outsource Phase 3 を条件付き記述へ訂正。環境変数は既定値より優先されるので既存の設定は残して支障なし（worker は Agent を持たず、深さは構造的に 2 で止まる）

## [1.2.1] - 2026-07-22

### Added

- **ネストしたサブエージェント生成の動作要件を明記（CLI v2.1.217 追従）** — Claude Code v2.1.217 からサブエージェントは既定でネスト生成不可となり、orchestrator（サブエージェント）→ worker の起動が harness に拒否される。環境変数 `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH`（`"2"`）が必須であることを、README §4（動作要件の正典）・outsource Phase 3（communicator の案内手順）・orchestrator の再投入規律（設定起因の拒否はリトライせず即上申）の三点に配線。なお同バージョンの同時実行サブエージェント数上限（既定 20）は、worker 同期起動運用のため影響なし

### Fixed

- **outsource.md 本文の実測日付の残存 2 箇所を除去** — v1.2.0 の Phase 3b 追記に development-only の日付（YYYY-MM-DD）が残り、構造テストの禁止トークン検査（date-like pattern）が赤のままリリースされていた。配布層の日付除去規律へ追従し、テストを green に復帰

## [1.2.0] - 2026-07-12

### Added

- **bg 起動＋ファイル watchdog による死活監視（/outsource Phase 3b）** — communicator→orchestrator の一段に限り background 起動を正式化し、同梱の `scripts/watchdog.sh`（対象リポの mtime 沈黙を検知して STALLED を 1 行発報）を Monitor で張る運用を追加。STALLED → TaskOutput 生死実測 → 静観／SendMessage 蘇生の**二段判定**を明文化（奥宮 v0.1 実装で実戦検証：stream stall 600s からの transcript 蘇生 1 回、偽陽性 2 パターン〔監視開始前の古い mtime での即発報／worker 初動の長考〕の是正を焼き込み）
- **orchestrator に stall 再開耐性の運用律** — TodoWrite 進捗表とファイル物証だけで現在地が復元できる状態を保つ（SendMessage transcript 再開で蘇生されうる前提。蘇生後は再検分を最小化し直ちに采配へ戻る）

### Changed

- outsource Phase 3 を「同期起動のみ」から「既定は同期（3a）、長丁場は bg＋watchdog（3b）」の二方式へ。worker 起動は従来どおり**常に同期のみ**（bg が許されるのは communicator→orchestrator の一段だけ）

## [1.1.3] - 2026-07-04

### Fixed

- **plan-sdd の生成テンプレートから旧 `rules/DEV.md` 参照を一掃（第三次レビュー）** — Phase 6 出力テンプレート冒頭の旧パスは、生成される全 `IMPLEMENTATION_PLAN.md` に存在しない参照を刻み続けるため「ConsiderateCoder 同梱の dev-rules 規範」表記へ修正。本文中の旧ファイル名通称「DEV.md の〜」6 箇所も dev-rules 表記へ統一し、旧 rules ファイル名（`DEV.md` / `OPS.md`）の再混入を test_stage3 の禁止トークンで恒久防止
- dig の allowed-tools から現行 harness に存在しない `TodoRead` を除去（v3.0.0 取り込み時の残骸）
- **README の preload 記述を実配線へ精密化** — `skills:` preload で注入されるのは dev-rules のみ（ops-rules は常時注入せず、`/plan-sdd` が計画へ織り込みブリーフ経由で届く）。両規範が注入されると読める旧記述を §2 ①と FAQ で書き分け。ops-rules 本文の `../dev-rules/SKILL.md` 相対参照も、preload 注入文脈ではパス基準を持たないため名前参照へ変更

## [1.1.2] - 2026-07-04

### Added

- **dev-rules に Compliance Marker 節** — 規範がコンテキストに載っているとき、報告末尾に `[dev-rules applied]` を一行記す行動カナリア。自己申告（「読んでいるか？」への作話リスク）に依存せず、規範配線の生死を応答から機械観測できる恒久の観測点（レビュー処方）

## [1.1.1] - 2026-07-04

### Fixed

- README の旧 `rules/` 表記の残存 2 箇所（§6 の規範参照・FAQ の衝突説明）を skills 表記へ追従

## [1.1.0] - 2026-07-04

### Changed

- **rules/ を skills/ へ一本化（構造変更）** — `rules/DEV.md`・`rules/OPS.md` を `skills/dev-rules/SKILL.md`・`skills/ops-rules/SKILL.md` へ移設。orchestrator / worker は frontmatter の `skills: dev-rules` により起動時に規範**全文**の注入を受ける（公式の正規配線。本文の Read 指示は不要になったため除去）
- **dev-rules を自己完結版に改稿** — 「System Prompt が既にカバーする汎用原則は繰り返さない」という旧 DEV.md の開幕宣言は、フルシステムプロンプトを受け取らないサブエージェント文脈で偽になるため（レビュー指摘）、General Principles 節（YAGNI・外科的変更・既存流儀への同調・テストが完了を定義）を備えた単体完結の規範へ書き直し
- plan-sdd の規範参照パスを skills/ へ追従。README の構造図・Why・FAQ（常時ロード案内は `.claude/rules/` → `skills/` への junction/symlink 方式へ）を更新

## [1.0.3] - 2026-07-04

### Fixed

- **dig / plan-sdd から `context: fork` を除去（最重大）** — AskUserQuestion はメイン会話の UI に依存し、サブエージェント（fork 含む）では tools に列挙しても**沈黙して**使えない（公式仕様）。fork のままでは質問フローが静かに推測へ退化する——対話が本体の dig は main 実行が本来の姿、plan-sdd も重い探索を Explore へ委譲済みで main 実行のコストは許容範囲（レビュー指摘）
- **orchestrator の同期起動規律を環境変化へ追従** — サブエージェントの既定が background 起動に変わったため（v2.1.198）、「run_in_background: false を毎回明示する（省略は不達側に倒れる）」と明文化

### Added

- README §8: `CLAUDE_CODE_SUBAGENT_MODEL` 環境変数が frontmatter の `model:` を黙って上書きする注意
- README FAQ: プラグイン配布 agent では `hooks` / `mcpServers` / `permissionMode` が無効・`Agent(worker)` 括弧構文はメインスレッド専用という強制力の上限（配布形態が強制力の上限を決める）

## [1.0.2] - 2026-07-04

### Fixed

- **プラグイン内参照を `${CLAUDE_PLUGIN_ROOT}` に統一** — plan-sdd / outsource の `../` 相対リンクは実行時 cwd（利用者プロジェクト）基準で解決されるため、インストール後に壊れていた（レビュー指摘）。dig の `agent:` 値も通例の小文字 `general-purpose` へ修正
- **rules を配電網に結線** — orchestrator / worker 本文に「作業前に `${CLAUDE_PLUGIN_ROOT}/rules/DEV.md` を Read」を明記、plan-sdd の前提に OPS.md を追加。「三者が同一規範を参照」が思想から実装になった
- **構造保証の対称化** — worker に `disallowedTools: Agent`（再委任禁止をプロンプトの文化から許可リストの法律へ）、orchestrator の tools から SendMessage を除去（往復禁止の運用律と所持道具を一致）

### Added

- README FAQ 2 件 — rules をセッション常時ロードしたい場合の案内（`.claude/rules/` へのコピー、junction/symlink 透過）と、agents に memory を持たせない設計判断（`memory:` は Read/Write/Edit を自動有効化するため、orchestrator の無筆記構造保証と構造的に排他）

## [1.0.1] - 2026-07-04

### Added

- **README「モデル配分チューニング指針」に communicator 項を追加** — Opus 以上（可能なら Fable / Mythos 級）× effort `xhigh` 以上を推奨。orchestrator が `inherit` 既定のため、main セッションの器がそのまま采配の器を兼ねる（communicator のモデル選択が二重に効く）ことを明記。「使い始める」章のアウトソース型の項からも同指針へ誘導

## [1.0.0] - 2026-07-04 — 初回リリース

### Added

- **`agents/orchestrator.md` / `agents/worker.md`** — 采配・委任・物証レビュー・進捗管理を担う司令官定義と、スコープ済みタスクの調査・実装・検証を完遂する実働定義（UseCase 層、2 エージェント）
- **`commands/plan-sdd.md` / `commands/outsource.md`** — Clean Architecture × TDD の実装計画書（`IMPLEMENTATION_PLAN.md`）を生成する SDD コマンドと、communicator - orchestrator - worker の三層委任フローを規定する新設コマンド（Interface 層）。いずれも引数無し呼び出しで使い方を表示
- **`commands/dig.md`** — 意図が固まる前の深掘りインタビューコマンド（隠れた前提・未検討リスク・暗黙の決定を選択肢付き質問で掘り起こす、v3.0.0 同梱）
- **README「使い始める」章** — インプットは意図（宣言的な成功像）であることの説明と書き方の例、`/dig` → `/plan-sdd` → ペアプログラミング型／アウトソース型の 2 パターン分岐を含む導入フロー
- **`rules/DEV.md` / `rules/OPS.md`** — Clean Architecture・TDD Flow・3-Strike Rule・Decision Priority、およびデプロイ・セキュリティ・コスト・LLM 統合防御のチェックリスト（Domain 層、2 規範）
- **`templates/outsource-report.template.html`** — 検収レポート & 理解度クイズ生成用の自己完結 HTML 雛形（外部リソース読み込みなし、`<details>` による JS 非依存のクイズ構造）
- **構造テスト（`tests/`）** — マニフェスト整合・frontmatter・namespace 相互参照・一般化漏れの禁止トークン検査・テンプレート自己完結性・marketplace エントリ整合を stdlib のみで検証する Stage 1-4 のテスト一式
