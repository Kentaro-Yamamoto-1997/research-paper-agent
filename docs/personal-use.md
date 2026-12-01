# 個人利用マニュアル

## 日常の起動

PowerShell でプロジェクトを開き、ChatGPT にログイン済みの Codex を起動します。Codex デスクトップでも同じプロジェクトを開けます。

```powershell
Set-Location "$env:USERPROFILE\Documents\research-paper-agent"
codex
```

個人設定はルートの `AGENTS.md` にあります。研究分野、読者レベル、Vault、フィードバックの保存先を変えるときはこのファイルを編集し、新しい Codex チャットを開きます。日本語を既定とし、学部〜修士初期を想定して、専門用語は必要に応じて英語も併記します。

## Zotero に登録してから読む

1. Zotero Desktop で論文を登録し、タイトル・著者・DOI を確認します。原文 PDF を添付します。訳文も添付されている場合は、原文の添付を区別します。
2. Codex に、タイトル、DOI、または確認済み Item Key を渡します。曖昧ならタイトルと著者を併記します。
3. まず `scan` で読む価値を判断します。スクリーニングは会話に表示され、承認された場合にのみ Zotero の状態を更新します。
4. `deep-read` では、精読後の興味に関する質問に回答します。精読ノートとフィードバックが保存されます。再利用できる手法があれば `method` を依頼します。
5. 複数の精読ノートと本人の関心の記録が揃ったら、`synthesis`、`direction`、`topic` を必要な順に依頼します。

PowerShell での読み取り例です。確認済みのキーや検索語を指定します。

```powershell
$env:ZOTERO_LOCAL = 'true'
$cli = '.\.paper-reader-runtime\Scripts\zotero-cli.exe'
& $cli --json get recent --limit 1
& $cli --json search "<タイトル断片または著者>" --limit 20
& $cli --json search --mode advanced --conditions '[{"field":"DOI","operation":"is","value":"10.1145/3731200"}]'
& $cli --json get metadata ITEM_KEY
& $cli --json get children ITEM_KEY
& $cli --json read ATTACHMENT_KEY --start-page 4 --end-page 5
& $cli --json read ATTACHMENT_KEY --start-page 4 --format image
```

式の添字、図の凡例、表の列が抽出テキストから読み取れない場合はページ画像を確認します。`zotero-cli open --help` で原本を開く構文を確認できます。本文の記述、著者の解釈、Codex の考察を分け、未確認箇所は明記します。

## 依頼例

| モード | Codex への依頼 |
| --- | --- |
| scan | `$paper-reader Zotero の「論文タイトル」をスクリーニングして。` |
| deep-read | `$paper-reader この論文を精読して保存して。式 (4) の変数と意味を基礎から説明して。` |
| method | `$paper-reader この論文の光学モデルと復元器を分析して、再利用可能な部分を手法カードに保存して。` |
| synthesis | `$paper-reader この2本の精読ノートを使い、光学モデルと復元の評価条件を横断比較して。` |
| direction | `$paper-reader 既読論文と私のフィードバックから、研究方向を分析して。` |
| topic | `$paper-reader 優先する研究方向をもとに、筆頭著者として取り組む候補テーマを検討して。` |

日本語の自然言語だけでも依頼できます。明示的に選ぶときは Codex CLI の `$` または `/skills` を使います。論文全体を訳して PDF などにする場合は、既存の `translate-book-ja` を選びます。

## 保存先

本番は MyBrain Vault 内の `論文読解/` です。精読ノートとフィードバックは `論文精読/単一論文/`、手法カードは `論文精読/手法カード/`、残りはそれぞれ `文献横断分析/`、`研究方向/`、`候補テーマ/` に保存します。検証用 Vault はプロジェクトの `personal-notes/verification-vault/` にあり、本番と分けています。

精読ノートには Zotero Item Key、タイトル、著者、発表年、確認できる場合は DOI、Zotero へのリンクを残します。同じ論文を処理するときは Item Key と DOI で既存ノートを探し、本人の注記を残して同じファイルを使います。

## タグ更新と資格情報

Zotero のローカル読み取りには、稼働中の Zotero への書き込み認可は不要です。ローカル書き込みを有効にするには、Zotero 10 の設定の「詳細」でこのコンピュータ上の他のアプリケーションとの通信を許可し、Zotero を起動した状態で以下を実行します。Zotero の承認ダイアログは本人が操作します。

```powershell
$env:ZOTERO_LOCAL = 'true'
& .\.paper-reader-runtime\Scripts\zotero-mcp.exe authorize-local --app-name 'research-paper-agent'
& .\.paper-reader-runtime\Scripts\zotero-mcp.exe authorize-local --status
```

クラウド経由の運用では、Zotero の [アカウント設定](https://www.zotero.org/settings/security) で本人が資格情報を発行し、`.env.example` のキーを使って `~/.codex/.env` に入力します。値をチャット、ソース、ログ、Vault に記載しないでください。クラウド設定が済んだ環境での読み取り確認は以下です。

```powershell
pwsh -NoProfile -File .\tools\zotero-work.ps1 --json get metadata ITEM_KEY
```

いずれの経路でも、タグを書き込んだら同じ経路から書誌情報を読み戻します。検証で変更するのは専用項目か指定した項目だけです。

## Skill と依存ツールの更新

- `.agents/skills/paper-reader` は `skills/paper-reader` を指すディレクトリ接合点です。修正は配布元だけで行い、Codex の新規チャットで反映を確認します。別のクローンで作り直す場合は、`.agents/skills` を作成してから `New-Item -ItemType Junction -Path .agents/skills/paper-reader -Target (Resolve-Path ./skills/paper-reader).Path` を実行します。
- 依存の `zotero-cli` は専用 Python 環境 `.paper-reader-runtime` にあります。更新は同じ Python の `-m pip install --upgrade 'zotero-mcp-server[pdf]'` で行います。その後 `python -m pip check` と `zotero-cli --help` 相当を専用環境の実行ファイルで確認します。
- CLI Skill は公式の `zotero-mcp install-skill --target agents --root <プロジェクトルート>` で登録します。更新時はインストーラの `--help` を確認し、既存ファイルとの差を確認してから更新します。グローバル Skill と翻訳用 Python 環境は別管理です。

## 障害対応

- Skill が出ない場合は、プロジェクトのルートを開いて `.agents/skills/paper-reader/SKILL.md` と `.agents/skills/zotero-cli/SKILL.md` の存在を確認し、Codex を再起動します。
- Codex でシェルの起動に失敗する場合は、PowerShell で上記の読み取りコマンドを実行し、取得した必要箇所を使って読解を続けられます。エラーを報告するときは資格情報と私的なパスを除いてください。
- 保存したノートが見えない場合は、Obsidian が MyBrain を開いているかと、保存が本番か検証用かを確認します。その他は [トラブルシューティング](troubleshooting.md) を参照してください。
