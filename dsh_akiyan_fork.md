# DeepSeek Harness akiyan fork 変更情報

[shiguredo/shiguredo](https://github.com/shiguredo/deepseek-harness/tree/shiguredo)（[`9624644c79e99820db3cb42271193af5b196be90`](https://github.com/shiguredo/deepseek-harness/commit/9624644c79e99820db3cb42271193af5b196be90)、0.4.0-alpha.1）を基礎にしています。[時雨堂 fork の変更情報](https://gist.github.com/voluntas/34ac1f8ced7052d69dc37f54fc57155c)に記載された変更を引き継ぎ、その上に以下の独自差分を1コミットで載せています。

**旧版から切り替える前に**、停止状態のデータを退避し、補助モデルの送信先を確認してください。初回起動でワークスペースと予約タスクの保存形式が変わります。[移行時の注意と検証結果](releases/2026-12-25-upstream.md)を参照してください。

本体は [akiyan/deepseek-harness の akiyan ブランチ](https://github.com/akiyan/deepseek-harness/tree/akiyan)。コミットメッセージはこのページの URL のみとし、変更の説明と運用文書はこのリポジトリで管理します。

## 標準認証への移行

ChatGPT 対応は時雨堂・pi-ai 標準の実装へ置き換えた。旧独自の `chatgpt` プロバイダー、専用アカウント RPC、独自認証カードは差分に含めない。

- ChatGPT プランは `openai-codex`（`OpenAI (ChatGPT plan)`）でログインする
- API キーは既存の `openai` で使う。API キー方式または `apiKeyEnv: OPENAI_API_KEY` を選び、追加の API キー専用プロバイダーは作らない
- 上流にある `openai` の任意の ChatGPT 認証も改変しない。上記は本 fork の使い分け方針
- 旧資格情報の自動変換・削除や会話ログの書き換えはしない。旧 `chatgpt` 利用者は再ログインし、セッションなどのプロバイダーを選び直す

`packages/client/ui-settings-models-signin/package.json` と `pnpm-lock.yaml` には、既存のサインイン画面が型参照に使う `@deepseek-ai/dsh-client-ui-model-selection` と、生成コードが実行時に使う `zod` を明記した。保存済み OAuth の自動更新は時雨堂の実装を使い、独自の認証処理や保存形式は追加しない。

[接続・移行手順](docs/sign-in-with-chatgpt.md)を参照する。

## 独自変更

### 1. 入力欄のプロンプト履歴

`packages/client/ui-conversation/src/client/input`

上流の履歴機構を使う。akiyan では編集中の下書きがある場合も履歴をたどれ、読み込み済み範囲より古い履歴も取得できる。空白のみの入力や連続する同一入力はスキップし、履歴の挿入は取り消せる。

- 入力欄の最初の可視行で ↑ を押すと、同じチャットで利用者が送ったプロンプトを新しい順に呼び出す。自動入力や文字のないメッセージは対象外
- 最後の可視行で ↓ を押すと新しい履歴へ進み、最新の次で呼び出し前の入力に戻る
- 通常の下書きでは複数行・折り返しの途中はカーソル移動を優先する。履歴表示中はカーソル位置にかかわらず上下で履歴を移動し、履歴が1件だけでも下キーで元の空欄・下書きへ戻れる。補完候補、範囲選択、IME、修飾キー付き上下の動作を維持する
- 履歴の表示・編集中も元の意味付き下書きを保存する。リロードと履歴の再送成功後は元の下書きを復元し、送信失敗時は再送内容を編集できる
- 古い履歴ページは必要時に取得する。待機中の編集・下書きへの復帰・入力欄の破棄を、遅れて到着した履歴で上書きしない
- 呼び出すのはテキストだけで、過去の添付ファイルを再追加しない。現在の添付欄は表示と通常の送信動作を維持する

### 2. Exa ウェブ検索

`packages/web/web-search-exa`、`packages/client/ui-settings-web-search-exa`、`packages/bundle/base`、`packages/bundle/web-app`

- 検索プロバイダー `exa` を同梱し、Ollama 検索と同じ設定フォーム部品で Exa の設定カードを提供する。プラグイン一覧では検索処理を「Exa検索」、設定UIを「Exa検索の設定」と表示する
- Exa の設定は専用スロット `plugins.akiyan` に登録し、「akiyan組み込みプラグイン設定」に表示する。PC では一覧で選んだ項目を右側で設定し、スマホでは一覧から詳細に進む。標準および時雨堂の設定グループとは分けて表示する。
- `EXA_API_KEY` があれば REST API の `POST /search`、なければ匿名 MCP の `web_search_advanced_exa` を使う。MCP の接続・JSON/SSE 処理は既存のクライアント SDK に任せる
- キーは資格情報ストアまたは起動環境から解決する。UI のキー保存・削除は資格情報 RPC を使い、設定ファイルへは書かず、保存後に入力を消す
- APIキー欄はログインパスワード型を使わず、伏字表示と自動入力無効化、パスワード管理拡張向けの除外指定を使う
- スイッチは検索だけを Exa に切り替え、ページ取得の選択は維持する。結果数は1〜100、既定5件。設定の保存・キーの存在確認では実検索しない
- 検索ごとに設定とキーを読み、引用できる URL・タイトル・ハイライト抜粋・公開日を既存の検索結果に渡す。新しいモデル向けツールは増やさない
- リダイレクトを拒否し、取消・時間制限・レスポンス上限を扱う。認証失敗時の匿名への切り替えや自動再試行は行わない
- [TonyDua の実装](https://github.com/TonyDua/dsh-web-search-exa)と[Exa 公式 MCP](https://github.com/exa-labs/exa-mcp-server)をプロトコルの参考にした

### 3. さくらのAI Engine プロバイダー

`packages/llm/llm-pi-ai/src/bundled-catalog.ts`

- [さくらのAI Engine](https://manual.sakura.ad.jp/cloud/ai-engine/02-howto.html) を同梱ルート `sakura-ai-engine` として追加する。Settings → Models のプロバイダー選択に表示され、アカウントトークン（`<UUID>:<シークレット>`）だけで使える
- 接続先は `https://api.ai.sakura.ad.jp/v1` の Chat Completions。エンドポイントが `max_completion_tokens` を無視するため、出力上限は `max_tokens` で送る
- tool call 対応の6モデル（gpt-oss-120b、DeepSeek-V4.1-Flash、GLM-5.3-Flash、Kimi-K2.7-Code、Qwen3.6-35B-A3B、gemma-4-31B-it）だけを載せる。非対応モデルに `tools` を送ると 400 になるため
- コンテキスト長・出力上限 32,000・画像入力可否は[公開仕様](https://manual.sakura.ad.jp/cloud/ai-engine/chat-models.html)に従う
- 推論レベルは[2026-11-19 の実 API 計測](releases/2026-11-19.md)を維持し、モデルごとに受け付ける値だけを出す。gpt-oss は low/medium/high、DeepSeek は off/low/high/xhigh/max、Kimi・GLM は `none` で思考が止まらないため off を出さない。今回の追随では実 API を再実行していない
- 同梱モデルの推論レベルはモデルごとの「レベル→送信値」表で持つ。Ollama Cloud と Akamai Inference の推論レベルや時間帯別の経路設定は時雨堂版を維持する

### 4. 次のメッセージの候補

`packages/api/session-controller`、`packages/core/session-store`、`packages/client/ui-conversation`

- 通常セッションの回答が終わると、空のメイン入力欄に次のメッセージの候補を薄い文字で1件表示する。サイドセッションでは生成しない。Tab または「挿入」で下書きに入るだけで、送信はしない。
- 採用した下書きを全消去するか取り消すと、同じ候補を追加のモデル呼び出しなしで再表示する。表示中の Esc でそのターンの候補を消せる。`/` と `@` の補完、日本語変換中のキー操作、候補がない場合の Tab によるフォーカス移動は従来どおり。
- **プラグイン → akiyan組み込みプラグイン設定 → 次のメッセージを提案** の「候補を表示」で切り替える。初期値はオン。「一般」にあった設定と保存先が同じなので、保存済みのオン・オフは引き継がれる。
- 候補生成は直近のやり取りの短い抜粋を、回答と同じモデル提供元への追加リクエストで送る。タイトルや翻訳などの補助モデル設定には従わず、経路の固定ができない場合は生成しない。候補の生成を止めるにはスイッチをオフにする。

### 5. セッションのプッシュ通知の管理

- [本体 fork 配下の Web Push バンドル](https://github.com/akiyan/deepseek-harness/tree/akiyan/plugins/session-web-push)を導入すると、ベルの付いた「セッションのプッシュ通知」が **プラグイン → akiyan組み込みプラグイン設定** に1件だけ表示される。本体機能のオン・オフとブラウザごとの通知設定はこの項目で扱う。プラグインを無効にしても項目は残り、そこから再有効化できる。
- 完了と要対応を個別に切り替えられ、セッションの「通知」タブで既定値を上書きできる。HTTP で開いた場合は通知の操作欄に代えて HTTPS 接続の案内を表示する。[HTTPS と通知設定の手順](docs/web-push-https.md)を参照する。

### 6. スマホの改行キー

`packages/client/ui-conversation`

- スマホ・タブレットと認識されたブラウザーでは、入力欄の改行キーは既定で改行し、メッセージを送信しない。送信ボタン、PC の Enter、明示的な Ctrl/Cmd+Enter は従来どおり。
- **プラグイン → akiyan組み込みプラグイン設定 → スマホの改行キー** で「改行キーで送信」をオンにすると以前の動作に切り替えられる。選択は現在のブラウザーに保存し、他の端末やブラウザーとは共有しない。

## 検証と運用

- [時雨堂 0.4.0-alpha.1 への追随・移行時の注意と検証](releases/2026-12-25-upstream.md)
- [時雨堂 0.3.0-rc.4 への追随と検証](releases/2026-12-20-upstream.md)
- [時雨堂 0.3.0-rc.3 への追随と検証](releases/2026-12-17-upstream.md)
- [時雨堂 0.3.0-alpha.1 への追随と検証](releases/2026-12-12-upstream.md)
- [スマホの改行キー設定と検証](releases/2026-12-06-mobile-enter.md)
- [Web Push バンドルの本体移管と検証](releases/2026-11-28-web-push-move.md)
- [セッションのプッシュ通知の初回検証記録](releases/2026-11-26-web-push.md)

- [次のメッセージの候補と検証記録](releases/2026-11-22.md)
- [時雨堂 0.2.3-alpha.3 への追随と検証](releases/2026-11-30-upstream.md)
- [時雨堂 0.2.3-alpha.2 への追随と実行要件](releases/2026-11-23-upstream.md)
- [標準 OAuth 更新の検証記録](releases/2026-11-22-upstream.md)
- [標準認証への移行記録](releases/2026-11-21.md)
- [Exa の設定](docs/exa-search.md)
- [接続手順](docs/sign-in-with-chatgpt.md)、[上流追従とコミット形式](docs/upstream-sync.md)、[復旧](docs/recovery.md)
- [認証・設定 UI の検証記録](releases/2026-11-12.md)、[プロンプト履歴の検証記録](releases/2026-11-13.md)、[さくらのAI Engine の検証記録](releases/2026-11-19.md)
- 各リリースの検証範囲はその記録に従う。過去の独自 ChatGPT 実装のテスト結果を標準認証へ流用しない。外部 OpenAI 通信を置き換えたテストと実通信は区別する
- 対象は Linux のローカル Web 版。Desktop 配布物、他 OS、実モデルによる一連の推論動作は検証記録の対象外
