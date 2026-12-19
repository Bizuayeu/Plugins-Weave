# Changelog

## [0.2.5] - 2026-12-19

### Changed

- **警告を全件 DevTools のコンソールにも出す**: トーストは先頭 3 件しか出さず、L00620 では 4 件目を読むために書き出し直しが要った。保存に成功したとき、警告があれば全件を `console.warn`（`[Fuhito] 警告 (N件):`）に出し、トーストの「ほかN件」の行にコンソールの案内を添える

## [0.2.4] - 2026-12-19

### Fixed

- **スキーマドリフト第六号〜第九号 `is_multiplayer`・`misty_jelly`・`offers_allowed`・`unavailable_actions` の警告ノイズ解消**: L00620 エクスポートで同時に出現した会話トップレベルの後付けフィールドを既知フィールド台帳に登録。実測記録は `docs/SCHEMA_NOTES.md` §3.1

## [0.2.3] - 2026-12-11

### Fixed

- **`EXPORTER_VERSION` 同期漏れ（再発）**: v0.2.2 で `src/content.js` の `EXPORTER_VERSION` が 0.2.1 のまま残り、Loop ヘッダの `Exporter: Fuhito v…` 行に古い版が出ていた。本版で manifest.json と再同期し、両者の一致を確かめるテスト `test/exporter_version.test.js` を足した（直す前の 0.2.1 対 0.2.2 で落ちることを確認、テスト 83→84 green）。書き出し済みの Loop のヘッダは直さない
- **README の無い計画書への参照を外した**: スコープの非対応範囲の参照先を、track されない `IMPLEMENTATION_PLAN.md` から要件定義書 §8 の Phase 2・3 へ移し、実装計画の所在を書いた一文を削った

## [0.2.2] - 2026-09-25

### Fixed

- **スキーマドリフト第四号 `is_archived`・第五号 `workspace_upgraded` の警告ノイズ解消**: L00598 エクスポートで同時に出現した会話トップレベルの後付けフィールドを既知フィールド台帳に登録。実測記録は `docs/SCHEMA_NOTES.md` §3.1

## [0.2.1] - 2026-09-20

### Fixed

- **`image` ブロックの生 JSON 混入を解消**: 画像を貼った会話（L00596）で、`content[]` の `image` ブロックが未知 type として生 JSON のまま Loop 本文に残っていた。ブロックは `file_uuid` しか持たず、同じメッセージの `files[]` から `[file: {name}]` 注記が出るため、本文からは除外する。`files[]` に対応が無い場合だけ `[image: {file_uuid}]` を残す
- **スキーマドリフト第三号 `has_assistant_outputs` の警告ノイズ解消**: 会話トップレベルの後付けフィールドを既知フィールド台帳に登録。実測記録は `docs/SCHEMA_NOTES.md` §3.1 / §3.3

## [0.2.0] - 2026-07-18

### Added

- **FR-7 タイトル上書き**: Loop 番号プロンプトに `L00553_自作タイトル` 形式まで入力すると、ファイル名のタイトルにセッション名（会話名）ではなく入力値を採用する。分割は最初の `_` のみ（タイトル内の `_` は保持）、sanitize は従来通り適用。`L00553_`（区切りだけ）は誤タイプ安全側でセッション名にフォールバック、`_タイトルだけ`（番号なし）はキャンセル扱い——「ツールは番号もタイトルも発明しない」原則の拡張（タイトル権限も人間の明示入力を最優先）。Domain に `parseLoopNumberInput` を新設（入力解釈とファイル名整形の分離）、テスト 67→80 green

### Fixed

- **`EXPORTER_VERSION` 同期漏れ**: v0.1.1 リリース時に `src/content.js` の `EXPORTER_VERSION`（Loop ヘッダの `Exporter: Fuhito v…` 行に出る値）が 0.1.0 のまま残っていた。本版で manifest.json と再同期

## [0.1.1] - 2026-07-18

### Fixed

- **スキーマドリフト第二号 `compaction_summary` の警告ノイズ解消**: claude.ai のコンテキスト圧縮機能由来と推定される `chat_messages[]` の後付けフィールドを既知フィールド台帳に登録。L00556 エクスポートの実測で FR-6 連鎖検証の通過＝全メッセージ保持を確認済みで、Loop の完全性に影響なし。台帳登録済みドリフトフィールドが警告を出さないことの回帰テストを追加（66→67 green）。実測記録と切り分けメモ（併発した no text block 警告は別事象）は `docs/SCHEMA_NOTES.md` §3.2

## [0.1.0] - 2026-07-16

Phase 0〜1 完成（要件定義書_Fuhito_LoopExporter_v0.3.md の Phase 分割）。claude.ai の内部 JSON API 直取得により、DOM 仮想スクロールに起因するまだら採取を構造的に解消する私用 Chrome 拡張の初版。

### Added

- **Domain**（`src/domain/`）: `message_tree.js`（`parent_message_uuid` 連鎖から current leaf path を解決）、`blocks.js`（FR-5 コンテンツブロック変換規則、未知 type は生 JSON を警告付き保全）、`integrity.js`（FR-6 完全性検証: 連鎖・件数・空・鮮度の4検証）、`loop_format.js`（FR-4 Loop 互換ドキュメント直列化、FR-7 ファイル名 sanitize）。fetch / chrome.* / DOM 非依存の純粋関数のみ
- **UseCase**（`src/usecase/export_conversation.js`）: 取得→ツリー化→検証→（合格時のみ）変換→保存のオーケストレーション。検証失敗時は `IntegrityError` を投げ、保存系を一切呼ばない（fail-closed の UseCase 層保証）
- **Adapter**（`src/adapter/`）: `claude_api_gateway.js`（orgId 解決・キャッシュ、conversation 取得、実スキーマ→中間表現マッピング、未知フィールド警告付き保全）、`loop_file_presenter.js`（LoopDocument→テキスト＋ファイル名）
- **Infrastructure**（`manifest.json` / `src/content.js`）: MV3 最小権限構成（`https://claude.ai/*` のみ、`downloads` 権限なし）。会話ページ判定・ボタン注入・Loop 番号入力プロンプト・完全性検証結果に応じた成功/エラートースト・Blob DL・連打防止（実行中ボタン disabled）
- **テスト**: `node --test` で 66 件 green。フィクスチャ二層運用（`test/fixtures/` 合成・track 対象、`test/fixtures/local/` 実レスポンス・`.gitignore`）
- **ドキュメント**: `README.md`（導入・日常運用・開発ループ・一次切り分け・セキュリティ）、`docs/SCHEMA_NOTES.md`（API 実測スキーマ SSoT、Phase 0 成果物）
