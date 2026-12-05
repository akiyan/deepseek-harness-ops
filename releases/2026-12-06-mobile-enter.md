# 2026-12-06: スマホの改行キー設定

## 本体の差分

- 本体は [`44d727d3526d3e4c5af49d37efdd06e49a69420d`](https://github.com/akiyan/deepseek-harness/commit/44d727d3526d3e4c5af49d37efdd06e49a69420d)。時雨堂の公開先頭 [`2182ab98aacc196f578f25cd0dfb58bdcfe9adf5`](https://github.com/shiguredo/deepseek-harness/commit/2182ab98aacc196f578f25cd0dfb58bdcfe9adf5) を唯一の親とする独自コミット1件にまとめた。旧公開版 `b28ae9d96cd0f8c5086c206455c361e305dd5102` はローカルのバックアップ参照に保持した。
- 変更内容と切り替え手順は[スマホの改行キー](../dsh_akiyan_fork.md#6-スマホの改行キー)を参照する。
- 新しい時雨堂の基準では pi-ai が 1.8.0 に更新され、Ollama Cloud に Ergo、GLM 5.4、Hy4 が加わった。さくらのAI Engine の既存6モデルとモデルごとの推論レベル設定は維持した。前の公開版でパッケージに宣言済みだったモデル選択 UI のワークスペース依存もロックファイルに記録した。

## 検証と制限

- `pnpm install --frozen-lockfile`、`pnpm run doc-sync`（43検査）、`pnpm run build:artifacts`（8検査）と、その後の `pnpm run build:check`（2検査）が通過。pi-ai の生成メタデータ、依存宣言、Cordis 構成、クライアントパッケージ、画面文言の検査も通過した。
- 入力・ショートカット、pi-ai・標準認証・モデル設定、Exa の関連131ファイル2,519件が通過した。その後、設定の型とイベント登録を修正し、影響する3ファイル196件を再実行した。
- `DSH_SNAPSHOT=replay pnpm run test:web:built` の対象11ファイル54件が通過。改行と送信、設定の保存、入力履歴・候補・フォーカス・ショートカット、プラグインと Exa の設定、モデル設定の復旧、標準ログインの開始とキャンセルを確認した。
- `verify-client-domain-graph` は旧公開版と同じ140件を報告した。旧公開版と候補の出力が完全に一致し、今回の差分で指摘が増えていないことを確認した。
- Android・iPhone はブラウザーの端末エミュレーションで確認した。改行だけを入力イベントとして送るソフトキーボードでは、設定をオンにしても改行する。実機のキーボード、実アカウントのログイン、有料 API 推論は未検証。
- 今回の公開作業で稼働環境の更新・再起動は行っていない。
