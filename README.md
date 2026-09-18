# Research Paper Agent

**Zotero + Codex/ChatGPT Work + Obsidian 的科研论文智能阅读与知识管理工作流**

Research Paper Agent 不是单纯的“PDF 摘要工具”，而是一套有状态的科研论文阅读工作流。它把论文定位、分阶段阅读、方法提炼、跨文献比较和研究选题连接起来，让每一步都能留下可追溯的结果。

核心链路是：

`Zotero → zotero-cli → paper-reader → Obsidian`

在 ChatGPT Work 或 Codex 中，Zotero 云端标签通过以下链路维护：

`ChatGPT Work / Codex → zotero-work.ps1 → Zotero Cloud`

## Features

- Zotero 原文优先：优先读取 Zotero 中已有的 PDF、全文和元数据。
- 快速筛读 `scan`：判断论文是否值得进入精读队列。
- 深度精读 `deep-read`：结构化分析研究问题、数据、方法、结果和局限。
- 方法拆解 `method`：提炼可复用的方法、数据处理和实验设计。
- 跨文献综合 `synthesis`：比较多篇论文的主题、方法、发现和分歧。
- 研究方向分析 `direction`：结合已有文献与兴趣反馈整理研究方向。
- 一作选题孵化 `topic`：基于证据提出可行的候选研究问题。
- Obsidian Markdown 自动沉淀，形成可检索的长期知识库。
- Zotero 阅读状态自动回写，保持阅读进度与知识库同步。
- ChatGPT Work Zotero bridge，统一处理凭证、UTF-8、云端读取和标签写入。
- 中文科研工作流，同时保留 Zotero、Codex、Obsidian 等技术名词。
- 明确区分论文事实、作者解释、综合判断和研究启发。

## Workflow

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
    ZC -. 阅读状态标签 .-> S
    ZC -. 阅读状态标签 .-> D
    ZC -. 方法处理标签 .-> M
```

`paper-reader` 根据任务进入 `scan`、`deep-read`、`method`、`synthesis`、`direction` 或 `topic`，分析结果输出到 Obsidian；`zotero-work.ps1` 负责将允许的工作流标签回写 Zotero。

## Reading modes

| 模式 | 解决什么问题 | 什么时候使用 | 主要输出 |
| --- | --- | --- | --- |
| `scan` | 这篇论文是否值得投入精读时间？ | 刚发现论文或建立待筛读队列时 | 筛读判断、理由、研究问题、数据和方法概览 |
| `deep-read` | 论文完整地做了什么、发现了什么？ | 论文进入精读队列后 | 结构化精读笔记、局限、兴趣反馈 |
| `method` | 哪些方法和流程可以复用？ | 需要复现、比较或提炼技术路线时 | 方法卡片、数据处理与复现要点 |
| `synthesis` | 多篇论文共同说明了什么？ | 已有多篇精读笔记后 | 跨文献比较、共识、分歧和研究空缺 |
| `direction` | 我的研究兴趣适合哪些方向？ | 有综合结果和明确兴趣反馈后 | 优先方向、备选方向及依据 |
| `topic` | 可以形成哪些一作研究问题？ | 方向分析完成且需要具体选题时 | 候选题目、数据、方法、贡献、风险和最小计划 |

## Zotero reading status

固定阅读状态标签为：

- `状态-待筛读`
- `状态-待精读`
- `状态-已精读`
- `状态-暂缓`
- `状态-略过`

同一篇论文只能有一个 `状态-*` 标签。工作流还可以使用 `处理-方法已拆`、`主题-*`、`方法-*` 和 `数据-*` 标签。完成方法卡片后增加 `处理-方法已拆`，并保留论文当前阅读状态；主题、方法和数据标签用于辅助检索与聚类。

用户可以使用 Zotero Saved Search 建立阅读看板：

```text
01｜待筛读
02｜待精读
03｜已精读
04｜暂缓
05｜略过
```

这样可以按阅读状态观察论文队列，并在 `scan`、`deep-read` 和 `method` 完成后自动更新相应标签。

## Repository structure

```text
research-paper-agent/
├── README.md
├── AGENTS.example.md
├── .env.example
├── .gitignore
├── skills/
│   └── paper-reader/
│       ├── SKILL.md
│       ├── references/
│       └── templates/
├── tools/
│   └── zotero-work.ps1
├── vault-template/
└── docs/
```

## Requirements

- Windows
- PowerShell
- Zotero Desktop
- `zotero-cli`
- Codex CLI 或 ChatGPT Work
- Obsidian（推荐，但 Markdown 本身也可以使用）

项目不写死具体版本号，以便使用者按照当前环境安装兼容版本。

## Quick start

### 1. Clone repository

```powershell
git clone <REPOSITORY_URL>
cd research-paper-agent
```

### 2. 安装或准备 zotero-cli

按照 `zotero-cli` 的安装说明完成安装，并确认命令可以在 PowerShell 中调用。需要解析输出时使用 `--json`。

### 3. 配置 Zotero API

将 Zotero 凭证放入用户自己的 `~/.codex/.env`：

```dotenv
ZOTERO_API_KEY=YOUR_ZOTERO_API_KEY
ZOTERO_LIBRARY_ID=YOUR_ZOTERO_LIBRARY_ID
```

请使用自己的凭证替换占位符，绝不要把真实凭证提交到 Git。`.env` 文件应保持在本地，并遵守项目的 `.gitignore` 规则。

### 4. 准备 Agent 配置

将 `AGENTS.example.md` 复制成 `AGENTS.md`，再根据自己的工作流调整默认偏好和路径。

```powershell
Copy-Item .\AGENTS.example.md .\AGENTS.md
```

### 5. 准备 paper-reader Skill

将 `skills/paper-reader` 复制或链接到 Codex Skill 目录：

```powershell
Copy-Item -Recurse .\skills\paper-reader .\.agents\skills\paper-reader
```

也可以根据本地 Skill 管理方式建立目录链接。

### 6. 准备 Obsidian Vault

根据需要将 `vault-template` 作为 Obsidian Vault 的基础目录，并在使用前确认保存位置和备份策略。

### 7. 测试 Zotero bridge

使用一个已经在自己 Zotero 库中核实的条目键测试云端 metadata 读取：

```powershell
powershell -ExecutionPolicy Bypass -File ".\tools\zotero-work.ps1" --json get metadata ITEM_KEY
```

脚本应读取本地 `.env` 中的凭证并调用 Zotero Cloud；请勿在终端输出或记录真实凭证。

## Usage

可以直接使用以下六个自然语言快捷命令：

- `快速筛读《论文标题》`
- `精读并保存这篇论文`
- `拆解并保存这篇论文的方法`
- `综合分析这些论文`
- `分析我的研究方向`
- `生成一作候选选题`

典型状态流转如下：

```text
待筛读
  → scan
待精读
  → deep-read
已精读
  → method / synthesis
  → direction
  → topic
```

具体的标签回写只修改允许的工作流标签；写入后必须再次读取 Zotero Cloud metadata 验证结果。

## Obsidian output

默认目录结构为：

```text
论文精读/
├── 单篇论文/
├── 方法卡片/
└── 兴趣反馈/

跨文献综合/
研究方向/
选题/
```

单篇论文使用以下命名：

```text
年份-中文短标题.md
```

Zotero Item Key 放在 Markdown 正文的“基本信息”中，用于精确追溯来源，不作为文件名前缀。方法卡片使用可复用的方法主题作为中文标题；兴趣反馈使用 `年份-中文短标题-兴趣反馈.md`。

## ChatGPT Work bridge

`tools/zotero-work.ps1` 用于处理 ChatGPT Work 任务与本地 Zotero 环境之间的边界。ChatGPT Work 可能无法直接继承本地 shell 的 Zotero 环境变量，因此脚本从用户自己的 `~/.codex/.env` 加载 Zotero 凭证，设置临时 UTF-8 环境和云端访问模式，再调用 `zotero-cli`。

统一调用链是：

```text
Work
  → .\tools\zotero-work.ps1
  → Zotero Cloud
```

脚本不会把 API Key 输出到终端。标签写入后，脚本调用链还必须再次读取云端 metadata，确认新状态已写入、旧状态已移除且同一论文没有多个 `状态-*` 标签。

## Research reliability

- 不编造论文没有写的内容、实验结果或用户反馈。
- 论文未说明的信息写“论文未说明”。
- 区分论文事实、作者解释、综合判断和研究启发。
- 统计相关不自动等同于因果关系。
- 不轻易声称“无人研究”；新颖性需要基于已有文献进一步核查。
- 不为了使用 AI 而强行加入机器学习或深度学习。
- `direction` 和 `topic` 必须建立在已有文献和明确兴趣证据上。
- 对不确定内容明确标注证据范围，不把研究假设写成已经得到的结果。

## Optional PDF parsing

当前默认使用 Zotero PDF + `zotero-cli`。对于双栏复杂 PDF、表格或公式解析较差、PDF 抽取失败，或者需要重复读取同一篇论文的情况，未来可以接入 MinerU，将 PDF 一次转换为 Markdown 缓存。

MinerU 当前不是核心依赖；没有 MinerU 也不影响 Zotero、`zotero-cli` 和 `paper-reader` 的基本工作流。

## Security

绝对不要提交以下内容：

- `.env`
- `auth.json`
- API Keys
- Zotero Library 私密信息
- 有版权限制的论文 PDF
- 私人 Obsidian 笔记

仓库已通过 `.gitignore` 默认排除这些内容。提交前仍应检查 `git status` 和待提交文件，避免将本地配置、凭证、私人路径或研究材料带入公开仓库。

## Roadmap

- MinerU PDF → Markdown 缓存层
- 更自动化的 Zotero Saved Search / Collection 初始化
- 跨平台脚本支持
- LLMWiki 等知识导航能力
- 更完善的安装脚本

## License

Copyright © 2026 wanyuyu420. All rights reserved.

This repository is publicly available for viewing, learning, and reference purposes only.

No license is granted to copy, modify, redistribute, sublicense, sell, commercially use, or republish this project or substantial portions of it without prior permission from the author.

If you would like to reuse this work in another project, publication, course, product, or commercial application, please contact the repository owner for permission.
