# インストール

Windows で Research Paper Agent を導入します。説明は日本語、コマンドと技術名は原表記です。

## 1. 環境要件

Windows、PowerShell、Zotero Desktop、`zotero-cli`、Codex CLI または ChatGPT Work を用意します。Obsidian は推奨で、Markdown ファイルは直接利用することもできます。固定バージョンの指定はありません。OS と各ツールの公式手順に従って互換性のある環境を用意してください。

## 2. リポジトリのクローン

```powershell
git clone <YOUR_REPOSITORY_URL>
cd research-paper-agent
```

個人設定、資格情報、研究資料をコミットに含めないでください。

## 3. Zotero の設定

ユーザー自身の `~/.codex/.env` に以下の項目を設定します。

```dotenv
ZOTERO_API_KEY=YOUR_ZOTERO_API_KEY
ZOTERO_LIBRARY_ID=YOUR_ZOTERO_LIBRARY_ID
```

値は自分の資格情報に置き換えます。実際の `.env` をコミットせず、API キーは `AGENTS.md` や GitHub に書かないでください。

## 4. AGENTS.md の設定

```powershell
Copy-Item ".\AGENTS.example.md" ".\AGENTS.md"
```

既定言語、Obsidian ディレクトリ、タグ規則、出力の好みを必要に応じて調整します。Zotero の資料を優先する規則、タグ更新後の検証、原本の書誌情報を保護する規則は維持します。すでに `AGENTS.md` がある場合は内容を照合し、必要な項目を反映してください。

## 5. paper-reader Skill の登録

```powershell
New-Item -ItemType Directory -Path ".\.agents\skills" -Force
Copy-Item ".\skills\paper-reader" ".\.agents\skills\paper-reader" -Recurse
```

初回登録用の例です。コピー後、`.agents/skills/paper-reader/SKILL.md` と同階層に `references/` と `templates/` があることを確認します。登録済みの場合は既存の設定を確認し、配下の対応するファイルを更新してください。

Codex CLI / IDE では `$` から `paper-reader` を選ぶか、`/skills` から選びます。日本語の自然言語でも依頼できます。ChatGPT Work では Skill が利用できる環境で `@` から選択します。検出されない場合は配置を確認し、必要に応じて再起動します。[OpenAI の Skill ガイド](https://learn.chatgpt.com/docs/build-skills)

## 6. Zotero CLI と外部 Skill

`zotero-cli` とその外部 Skill の配布元が案内する手順でインストールします。確認していないインストールコマンドを流用しないでください。設定例は Skill を `.agents/skills/zotero-cli/SKILL.md` から参照します。

```powershell
zotero-cli --help
zotero-cli search "<keyword>" --limit 20
```

認証や設定が必要なら `zotero-cli` 自身の説明に従って設定します。

## 7. Obsidian の設定

`vault-template` を Vault の雛形とするか、中のディレクトリを既存 Vault に追加します。Vault を開く際は保存先を明示します。既定のルート直下は `論文精読/`、`文献横断分析/`、`研究方向/`、`候補テーマ/` です。精読ディレクトリには単一論文、手法カード、興味フィードバック用の場所があります。興味フィードバックの保存先は [README](../README.md#obsidian-への保存) の記載を確認し、使用する `AGENTS.md` で指定してください。普通の Markdown エディタでもファイルを開けます。旧版から引き継ぐ場合は、タグと Vault の保存先を [移行ガイド](migration.md) で照合してください。

## 8. Zotero Work ブリッジの読み取り確認

ChatGPT Work 用のブリッジは、ユーザーの資格情報を読み込んで Zotero Cloud にアクセスします。自分のライブラリの確認済み Item Key を使って読み取りだけを試します。

```powershell
powershell -ExecutionPolicy Bypass -File ".\tools\zotero-work.ps1" --json get metadata ITEM_KEY
```

`ITEM_KEY` を実際のキーに置き換えます。実際の Item Key を公開文書、例、コミットに含めないでください。スクリプトは API キーを端末に出力しません。

## 9. 論文検索の確認

```powershell
zotero-cli search "<paper title keywords>" --limit 20
```

目的の論文を見つけ、Item Key を取得し、書誌情報を読めることを確認します。見つからなければ短いタイトル断片、主要な名詞、著者情報などを試します。既存の Zotero 添付をすぐに再ダウンロードしないでください。

## 10. 利用開始

[6モードの利用例と出力例](examples.md)を参照してください。典型的な流れは、スクリーニング待ち → `scan` → 精読待ち → `deep-read` → 精読済み → `method` / `synthesis` → `direction` → `topic` です。

## 11. よくある問題

Zotero 検索、ChatGPT Work の環境変数、タグの文字化け、PDF の解析失敗は [トラブルシューティング](troubleshooting.md) を参照してください。実際のコマンド、エラー、利用モードを控え、資格情報をログに出さないでください。

## 12. データ保護

`.env`、`auth.json`、API キー、非公開の Zotero ライブラリ情報、著作権に制約のある PDF、個人の Obsidian ノートをコミットしないでください。コミット前にステージ済みのファイルを調べ、資格情報、ユーザー名、私的なパス、実際の Item Key、個人の論文資料が含まれていないことを確認してください。
