# CData Connect AI MCP Connector Plugin

Microsoft 365 Copilot Cowork 向けプラグイン。CData Connect AI の MCP サーバーに接続し、kintone・Salesforce・Dynamics 365 など 350 種類以上のエンタープライズデータソースへのリアルタイムアクセスを提供します。

## 概要

| 項目 | 内容 |
|------|------|
| MCP サーバー URL | `https://mcp.cloud.cdata.com/mcp` |
| 認証方式 | OAuthPluginVault（OAuth 2.0） |
| 対応データソース | kintone, Salesforce, Dynamics 365, データベース等 350+ |

## ファイル構成

```
cdata-connect-ai-plugin/
├── manifest.json    # Teams アプリマニフェスト（referenceId はプレースホルダー）
├── color.png        # カラーアイコン（192 × 192 px）
├── outline.png      # アウトラインアイコン（32 × 32 px）
├── build.sh         # パッケージビルドスクリプト（Mac/Linux）
├── build.ps1        # パッケージビルドスクリプト（Windows）
└── README.md        # このファイル
```

## パッケージのビルド

`manifest.json` の `referenceId` はプレースホルダー（`{{REFERENCE_ID}}`）になっています。
ビルドスクリプトを使って referenceId を注入した zip ファイルを生成してください。

**Mac / Linux:**

```bash
./build.sh "YOUR_REFERENCE_ID"
```

**Windows (PowerShell):**

```powershell
.\build.ps1 -ReferenceId "YOUR_REFERENCE_ID"
```

出力ファイル名を指定する場合:

```bash
# Mac/Linux
./build.sh "YOUR_REFERENCE_ID" my-plugin.zip

# Windows
.\build.ps1 -ReferenceId "YOUR_REFERENCE_ID" -Output "my-plugin.zip"
```

> **注意**: 生成された zip ファイルには referenceId が含まれます。`.gitignore` により zip は Git 管理から除外されています。

## セットアップ手順

### Step 1: CData Connect AI のコネクション追加

1. [CData Connect AI](https://jp.cdata.com/ai/) にログイン
2. **Sources** → **＋Add Connection** からデータソース（例：kintone）を選択
3. 接続情報を入力して保存
4. **Permissions** タブでアクセス可能なユーザーを設定

### Step 2: OAuth カスタムアプリの作成

1. 画面右上の歯車アイコンから **Settings** を開く
2. **Security** → **OAuth Apps** → **＋Create App** をクリック
3. 以下を設定して **Confirm**

| プロパティ | 値 | 備考 |
|---|---|---|
| Name | 任意（例：CopilotCowork） | 管理用の名前 |
| Authentication Flow | User-based (Authorization Code) | |
| Callback URL | `https://teams.microsoft.com/api/platform/v1.0/oAuthRedirect` | 固定 |

4. 発行された **Client ID** と **Client Secret** を控えておく

### Step 3: Microsoft Developer Portal での OAuth クライアント登録

1. [Microsoft Developer Portal](https://dev.teams.microsoft.com/tools) にアクセス
2. **ツール** → **OAuth クライアントの登録** → **新しいクライアントを登録**
3. 以下を入力して保存

| 項目 | 値 |
|---|---|
| 登録名 | `CData Connect AI OAuth` |
| ベース URL | `https://mcp.cloud.cdata.com/mcp` |
| クライアント ID | Step 2 で発行された Client ID |
| クライアントシークレット | Step 2 で発行された Client Secret |
| 承認エンドポイント | `https://cloud-login.cdata.com/authorize` |
| トークンエンドポイント | `https://cloud-login.cdata.com/oauth/token` |
| PKCE | 有効 |
| クライアントパスワード認証方法 | 要求本文パラメーター（既定値） |

4. 発行された **参照 ID（Registration ID）** を控えておく

### Step 4: パッケージの作成

ビルドスクリプトを使って、Step 3 で取得した参照 ID を注入した zip ファイルを生成します。

```bash
# Mac/Linux
./build.sh "Step 3 で取得した参照 ID"

# Windows (PowerShell)
.\build.ps1 -ReferenceId "Step 3 で取得した参照 ID"
```

`cdata-connect-ai-plugin.zip` が生成されます。

### Step 5: Microsoft 365 管理センターからのアップロード

1. Microsoft 365 管理センターにサインイン
2. **エージェント** → **すべてのエージェント** → **＋エージェントの追加**
3. **カスタムアプリのアップロード** から `cdata-connect-ai-plugin.zip` をアップロード
4. 公開対象ユーザーを設定して **公開**

### Step 6: Copilot Cowork での動作確認

1. Copilot Cowork のチャット画面の **＋** ボタン → **プラグインの管理** → **プラグイン参照**
2. 登録したプラグインを選択して **追加**
3. **接続** ボタンをクリックし、CData Connect AI の OAuth 認証を完了
4. チャット画面でデータを参照してみましょう

```
kintone の今月の案件情報を一覧にしてください。
```

## 認証フロー

```
Cowork → manifest.json の referenceId を参照
      → Teams Plugin Vault から OAuth トークンを取得
      → MCP サーバーリクエストに Bearer トークンを付与
      → https://mcp.cloud.cdata.com/mcp へ接続
      → CData Connect AI 経由でデータソースにアクセス
```

## 注意事項

- `manifestVersion: devPreview` を使用しているため、プレビュー機能です
- サイドロードは開発・テスト目的のみに使用してください
- 本番環境への展開前に Microsoft 365 App Store の審査が必要です
- `referenceId` などの認証情報は `manifest.json` にハードコードしないでください

## 関連リンク

- [CData Connect AI](https://jp.cdata.com/ai/)
- [Copilot Cowork 公式ドキュメント](https://learn.microsoft.com/ja-jp/microsoft-365/copilot/cowork/)
- [Microsoft Developer Portal](https://dev.teams.microsoft.com/tools)
- [お問い合わせ](https://jp.cdata.com/contact/)
