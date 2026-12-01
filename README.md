# Research Paper Agent

**Zotero + Codex / ChatGPT Work + Obsidian で研究論文を読み、知識を蓄積するワークフロー**

論文の特定、段階的な読解、手法の抽出、論文間の比較、研究テーマの選定をつなぎ、各段階の根拠を後からたどれるようにします。読解状態は Zotero に、分析と関心の記録は検索可能な Markdown ノートとして Obsidian Vault に蓄積します。

- 読解と保存の経路は `Zotero → zotero-cli → paper-reader → Obsidian` です。利用可能な Zotero の PDF、全文、書誌情報を優先します。
- クラウドタグの操作経路は `ChatGPT Work / Codex → zotero-work.ps1 → Zotero Cloud` です。ラッパーは資格情報、UTF-8、クラウドの読み取りとタグ操作の入口を統一します。
- 分析、質問、操作結果、エラーの説明は既定で日本語です。出力言語の明示指定に従い、論文タイトル、引用原文、書誌情報、技術名などは原表記を維持します。

```mermaid
flowchart LR
    Z[Zotero] --> C[zotero-cli]
    C --> P[paper-reader]
    P --> S[scan]
    P --> D[deep-read]
    P --> M[method]
    P --> Y[synthesis]
    P --> R[direction]
    P --> T[topic]
    S --> O[Obsidian]
    D --> O
    M --> O
    Y --> O
    R --> O
    T --> O
    W[ChatGPT Work / Codex] --> B[tools/zotero-work.ps1]
    B --> ZC[Zotero Cloud]
    ZC -. 読解状態タグ .-> S
    ZC -. 読解状態タグ .-> D
    ZC -. 手法処理タグ .-> M
```

## 読解モード

`paper-reader` は依頼に対応する参照プロンプトを一つ読みます。通常は `scan → deep-read → 必要に応じて method` と進みます。精読ノートが複数たまったら、依頼に応じて `synthesis → direction → topic` に進みます。

| モード | 入力と処理 | 主な出力 |
| --- | --- | --- |
| `scan` | 発見直後や選別待ちの論文について、書誌情報、要旨、必要箇所を確認 | 精読の要否、理由、問い、データと手法の概観 |
| `deep-read` | 精読対象の論文を構造的に読解 | 問い、データ、手法、結果、限界、興味フィードバック |
| `method` | 手法の再現、比較、技術的な流れの抽出を目的に関連節を読む | 手法カード、データ処理と再現の要点 |
| `synthesis` | 複数の精読済み論文を比較 | 横断比較、共通見解、相違点、研究上の空白 |
| `direction` | 横断分析と明示的な興味フィードバックを研究基盤と照合 | 優先方向、代替方向、根拠 |
| `topic` | 方向分析後に根拠をもとに研究テーマを具体化 | 候補テーマ、データ、手法、貢献、リスク、最小限の研究計画 |

[各モードの利用例と出力例](docs/examples.md)で、自然言語と明示的な Skill 指定の両方を確認できます。

## Zotero の読解状態

| 日本語版のタグ | 意味 |
| --- | --- |
| `状態-スクリーニング待ち` | スクリーニング待ち |
| `状態-精読待ち` | 精読待ち |
| `状態-精読済み` | 精読済み |
| `状態-保留` | いったん保留 |
| `状態-見送り` | 見送り |

1本につき `状態-*` は一つです。手法カードを保存したら、現在の読解状態を維持して `処理-手法分析済み` を追加します。検索や分類の補助には `テーマ-*`、`手法-*`、`データ-*` を使えます。

Zotero の Saved Search で読解待ちの一覧を作れます。日本語の名前の例を以下に示します。

```text
01｜スクリーニング待ち
02｜精読待ち
03｜精読済み
04｜保留
05｜見送り
```

スクリーニング待ちの論文は `scan` で精読待ち、保留、見送りに振り分けます。`deep-read` が完了し精読ノートを保存できたら精読済みに進みます。タグ書き込みは許可済みワークフロータグに限り、書き込み後は必ず Zotero Cloud から書誌情報を読み戻します。

## 構成

```text
research-paper-agent/
├── README.md
├── AGENTS.example.md
├── .env.example
├── .gitignore
├── skills/paper-reader/
│   ├── SKILL.md
│   ├── references/    モードごとの読解・分析指示
│   └── templates/     精読ノートと興味フィードバック
├── tools/
│   └── zotero-work.ps1
├── vault-template/
└── docs/
```

## 導入

Windows、PowerShell、Zotero Desktop、`zotero-cli` とその Skill、Codex CLI または ChatGPT Work が必要です。Obsidian は推奨です。普通の Markdown エディタでも保存済みノートを利用できます。ツールは固定バージョンを指定していません。

1. 自分のリポジトリ URL を使ってクローンし、プロジェクトを開きます。
2. `zotero-cli` と外部 Skill を用意します。CLI が PowerShell から呼べることを確認し、出力の解析には `--json` を使います。
3. `.env.example` を参考に、ユーザーの `~/.codex/.env` に `ZOTERO_API_KEY` と `ZOTERO_LIBRARY_ID` を設定します。
4. `AGENTS.example.md` を `AGENTS.md` にコピーし、保存先や出力の好みを設定します。
5. `skills/paper-reader` をプロジェクトの `.agents/skills/paper-reader` に丸ごとコピーします。既存環境に応じてディレクトリリンクでも登録できます。
6. `vault-template` を Vault の雛形として利用できます。利用前に保存先とバックアップ方法を確認します。
7. 自分の Zotero ライブラリで確認済みの Item Key を使い、ブリッジによるクラウド書誌情報の読み取りを試します。

日常の起動とローカル Zotero 連携は [個人利用マニュアル](docs/personal-use.md) を参照してください。

手順とコマンドは [インストールガイド](docs/installation.md)、エラーの確認方法は [トラブルシューティング](docs/troubleshooting.md) を参照してください。

## Obsidian への保存

パスは指定 Vault からの相対パスです。以下は日本語版の保存ディレクトリです。

```text
論文精読/
├── 単一論文/
├── 手法カード/
└── 興味フィードバック/
文献横断分析/
研究方向/
候補テーマ/
```

単一論文ノートの名前は `発表年-日本語の短いタイトル.md`、興味フィードバックは `発表年-日本語の短いタイトル-興味フィードバック.md` です。手法カードには再利用する手法に基づいた日本語タイトルを付けます。Zotero Item Key はファイル名の先頭に付けず、「基本情報」に保存します。手法カードや横断分析は出典ノートへリンクします。研究方向やテーマ選定では、過去のノートと本人の回答を再利用します。

日本語版の設定例では興味フィードバックの保存先を `論文精読/単一論文/` とし、Vault テンプレートには別途 `論文精読/興味フィードバック/` が用意されています。利用するディレクトリは `AGENTS.md` で確認してください。既存ノートとリンクの参照には実際のファイル名を使います。

## ChatGPT Work の Zotero ブリッジ

ChatGPT Work はローカルシェルの環境変数を直接引き継げない場合があります。`tools/zotero-work.ps1` は `~/.codex/.env` から資格情報を読み込み、一時的に UTF-8 とクラウドモードを設定して `zotero-cli` を呼びます。API キーは端末に出力しません。タグ更新後は同じ経路でクラウド書誌情報を再取得し、新状態、旧状態の削除、状態タグが一つであることを確認します。

## 研究上の信頼性

- 論文にない情報、実験結果、ユーザーの回答は捏造しません。記述がなければ「論文に記載なし」とします。
- 論文の事実、著者の解釈、総合判断、研究への示唆を区別します。
- 統計的な関連を因果関係として扱いません。
- 「誰も研究していない」と軽々しく述べません。新規性は既存文献を追加確認します。
- AI の利用自体を目的に機械学習や深層学習を加えません。
- `direction` と `topic` は既読文献と明示的な興味を根拠とします。
- 不確かな情報では根拠の範囲を明示し、仮説を結果として扱いません。

## PDF 解析

既定では Zotero の PDF と `zotero-cli` を使います。複雑な段組み、表・数式の抽出精度、抽出失敗、同じ PDF の反復利用に対応する将来の選択肢として MinerU による Markdown キャッシュが挙げられています。現在の基本ワークフローに MinerU は不要です。

## データ保護

`.env`、`auth.json`、API キー、Zotero ライブラリの非公開情報、著作権に制約のある PDF、個人の Obsidian ノートをコミットしないでください。`.gitignore` の除外設定に加え、コミット前に `git status` とステージ済みのファイルを確認し、ローカル設定、資格情報、私的なパスや研究資料が含まれていないことを確認します。

## 原版との差分

日本語版では表示と既定出力の言語を日本語にし、新規ノートに日本語の短いファイル名を使います。Codex が読み込める YAML フロントマターに修正し、元の Skill 登録方法を補足しました。英語のモード名と設定キーを引き継ぎ、Zotero のタグ、Saved Search の名前の例、Vault ディレクトリ、論文キャッシュの名前を日本語化しました。旧版から引き継ぐ場合は、[移行ガイド](docs/migration.md)の対照表でタグ、検索条件、保存先を対応づけてください。

Zotero と Obsidian の連携は Item Key、Markdown ノートの参照、読解状態タグで構成されます。Obsidian ノートへのリンクを Zotero 側へ書き戻す機能、双方向同期、専用の履歴データベース、Saved Search の自動作成は原版でも未実装です。

## 今後の計画（原版）

- MinerU による PDF → Markdown キャッシュ
- Zotero Saved Search / Collection の初期設定の自動化
- スクリプトのクロスプラットフォーム対応
- LLMWiki などによる知識のナビゲーション
- インストールスクリプトの拡充

## License

Copyright © 2026 wanyuyu420. All rights reserved.

This repository is publicly available for viewing, learning, and reference purposes only.

No license is granted to copy, modify, redistribute, sublicense, sell, commercially use, or republish this project or substantial portions of it without prior permission from the author.

If you would like to reuse this work in another project, publication, course, product, or commercial application, please contact the repository owner for permission.
