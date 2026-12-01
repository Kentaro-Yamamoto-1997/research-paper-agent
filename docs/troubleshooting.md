# トラブルシューティング

実行したコマンドとエラー原文を控え、資格情報や私的なパスを出力しないでください。

## 1. Zotero に論文があるのに zotero-cli で見つからない

```powershell
zotero-cli search "<タイトルの短い一部>" --limit 20
```

タイトル冒頭の連続4〜8語、より短い断片、主要な名詞、第一著者の姓、年、DOI または論文番号の順で試します。長い英語タイトルだけに頼らず、既定で semantic search を使いません。検索の不発だけで Web からダウンロードしません。Zotero の PDF があればそれを優先します。

## 2. ChatGPT Work から Zotero の環境変数を読めない

Work とローカルシェルの実行環境の違いで起こる場合があります。`ZOTERO_API_KEY` と `ZOTERO_LIBRARY_ID` は、次のラッパーを通じて読み込みます。

```powershell
powershell -ExecutionPolicy Bypass -File ".\tools\zotero-work.ps1" --json get metadata ITEM_KEY
```

`ITEM_KEY` を自分のライブラリに実在するキーに置き換えます。API キーを `AGENTS.md` に書かせたり、会話やログに表示したりしないでください。

| エラー識別子 | 確認箇所 |
| --- | --- |
| `ENV_FILE_NOT_FOUND` | `~/.codex/.env` が見つかりません。ファイルの場所を確認します。 |
| `ZOTERO_API_KEY_NOT_LOADED` | API キーが読み込まれていません。設定キーと値をローカルで確認します。 |
| `ZOTERO_LIBRARY_ID_NOT_LOADED` | ライブラリ ID が読み込まれていません。設定キーと値をローカルで確認します。 |

## 3. Zotero が local-only と表示され、タグを書けない

`ZOTERO_LOCAL=true` は既定でローカルを読む設定です。ChatGPT Work では `zotero-work.ps1` を経由して Zotero Cloud に書き込みます。local-only だけで API 権限の失効を判断せず、ラッパーの実行、資格情報の読み込み、クラウド書誌情報の読み取りを確認します。タグ更新後は必ずクラウドから書誌情報を読み戻します。

## 4. Zotero の日本語や既存タグが文字化けする

端末の表示エンコーディングが原因の場合があります。ラッパーは PowerShell の入出力を UTF-8 にし、次を設定します。

```powershell
$env:PYTHONUTF8 = '1'
$env:PYTHONIOENCODING = 'utf-8'
```

クラウドの書誌情報を読み直して実際のタグを検証します。表示の文字化けだけでタグを削除しないでください。

## 5. タグ書き込み後に Zotero Desktop で見つからない

ラッパーの書き込み先は Zotero Cloud です。Zotero Desktop で同期し、論文を選び、右側のタグパネルを開きます。通常のタグは既定でタイトルの後ろに直接表示されません。

## 6. Zotero Saved Search の件数が更新されない

`状態-スクリーニング待ち`、`状態-精読待ち`、`状態-精読済み`、`状態-保留`、`状態-見送り` のいずれかが実際に付いていることと、論文につき `状態-*` が一つであることを確認します。必要に応じて Desktop を同期し、Saved Search を開き直すか更新します。

## 7. PDF の outline 取得に失敗する、または PyMuPDF が見つからない

```text
PyMuPDF (fitz) is required
```

このようなエラーでは、`zotero-cli` または `zotero-mcp` の文書に従って PDF の依存関係を補います。インストールコマンドを推測しないでください。outline が失敗しても、`read` で本文を読める場合は `paper-reader` を継続できます。

## 8. PDF の read で UnicodeEncodeError が発生する

端末のエンコーディングを確認します。PowerShell で一時的に UTF-8 を有効にできます。

```powershell
$env:PYTHONUTF8 = '1'
$env:PYTHONIOENCODING = 'utf-8'
[Console]::InputEncoding = [System.Text.UTF8Encoding]::new()
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new()
$OutputEncoding = [System.Text.UTF8Encoding]::new()
```

エラーだけから PDF の破損を判断しません。再取得時も、実際に出力された範囲と失敗箇所を記録します。

## 9. PDF の解析が遅い

既定の経路は `Zotero PDF → zotero-cli → paper-reader` です。次の場合に限り MinerU を検討します。

- 2段組の順序が大きく崩れる。
- 表や数式の解析精度が低い。
- PDF 抽出が失敗する。
- 同じ PDF を頻繁に読み直す。
- 特定の1本について解析が長期にわたり明らかに遅い。

MinerU は任意の拡張です。

## 10. Codex に custom / PROXY_MANAGED / 401 が表示される

以前のカスタムプロバイダーや認証設定が残っている場合があります。`~/.codex/config.toml`、`~/.codex/auth.json`、`~/.codex/.env` について、`model_provider = "custom"`、`PROXY_MANAGED`、古い `base_url`、以前のカスタムモデル設定を確認します。設定変更前にバックアップを取り、整理する際はアプリが実際に読む設定元を確認します。実際の API キーを文書、ログ、Issue に含めないでください。

## 11. AGENTS.md の変更がすぐに反映されない

既存のタスクが開始時のルールを使い続けている場合があります。`AGENTS.md` を保存し、Codex または Work で新規タスクを開き、必要に応じてアプリを再起動します。同じルールを何度も書き直す必要はありません。

## 12. Obsidian に新しいノートが表示されない

指定ディレクトリへの実ファイルの書き込み、Obsidian が開いている Vault、`発表年-日本語の短いタイトル.md` の命名を確認します。Obsidian は Markdown を直接読みます。MCP を経由せず、ファイルシステムで存在、内容、パスを確認できます。

## 13. 手法カードと単一論文ノートの使い分け

単一論文ノートは問い、データ、手法、結果、限界を含む `deep-read` の結果を保存します。手法カードには、データ処理、実験設計、主要パラメータ、適用条件など、複数論文で再利用できる手法知識だけを保存します。論文ごとに機械的に作成したり、論文全体の要約を重複させたりしないでください。

## 14. 状態タグの流れ

- `状態-スクリーニング待ち` → scan → `状態-精読待ち`、`状態-保留`、`状態-見送り` のいずれか
- `状態-精読待ち` → deep-read と保存成功 → `状態-精読済み`
- method で手法カードを保存 → `処理-手法分析済み` を追加。すでに `状態-精読済み` なら維持し、それ以外の読解状態も維持

論文につき `状態-*` は一つです。切り替えは旧状態を外してから新状態を付け、毎回クラウドから書誌情報を読み直して検証します。

## 15. 障害調査時のデータ保護

`.env`、`auth.json`、API キー、Library ID、私的な Zotero URL、著作権に制約のある PDF、個人の Obsidian ノート、ローカル絶対パスを GitHub にコミットしないでください。

解決しない場合は OS、Codex CLI と ChatGPT Work のどちらか、実際の `zotero-cli` コマンド、エラー原文、`zotero-cli --help` の実行可否を記録します。
