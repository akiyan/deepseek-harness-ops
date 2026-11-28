# 2026-11-28: Web Push バンドルの本体移管

- 時雨堂の基準: `910e68d8c187f445d6f42d365a578b3bf336d0ed`
- 本体候補: `7e4fcf3d5e323cecbd090c01ab0c5b7065dae312`

[本体 fork の `plugins/session-web-push`](https://github.com/akiyan/deepseek-harness/tree/akiyan/plugins/session-web-push) に任意導入のバンドルを移した。パッケージ名・プラグイン ID・通知データの形式・依存ロックに変更はない。旧ローカル導入の移行は [HTTPS と通知設定の手順](../docs/web-push-https.md#通知バンドルを導入する)を参照する。

## 検証

- 本体側のバンドルディレクトリで `npm ci --ignore-scripts`、`npm test`（36件）、`npm pack --dry-run --ignore-scripts` を実行。配布ファイルに実装・設定・翻訳・アイコン・サービスワーカーが含まれることを確認した。
- `pnpm run build:artifacts`、続けて `pnpm run build:check`、`pnpm run doc-sync` が通過。
- `DSH_TEST_SESSION_WEB_PUSH=1 DSH_SNAPSHOT=replay pnpm run test:web:built apps/web/tests/session-web-push.e2e.ts` が2件通過。組み立て済み Web の隔離プロファイルで設定の切り替え、実バンドルの HTTP 向け案内と購読用リクエストが出ないこと、サービスワーカーの配信を確認した。外部プッシュサービスや実端末への送信は未検証。
- 稼働プロファイルの参照先は変更していない。旧 ops の作業コピーは、その参照先を切り替えるまで保持する。
