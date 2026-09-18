# Installation

本文说明如何在 Windows 环境中准备 Research Paper Agent。默认使用中文说明，命令和技术名称保持英文。

## 1. 环境要求

需要准备以下环境：

- Windows
- PowerShell
- Zotero Desktop
- `zotero-cli`
- Codex CLI 或 ChatGPT Work
- Obsidian（推荐但非强制，Markdown 文件也可以直接使用）

项目不要求固定版本号。请根据当前系统和工具的官方安装方式准备兼容环境。

## 2. 克隆项目

使用你自己的仓库地址克隆项目：

```powershell
git clone <YOUR_REPOSITORY_URL>
cd research-paper-agent
```

不要将私人配置、凭证或研究资料放入仓库目录后提交。

## 3. 配置 Zotero

准备 Zotero API 凭证：

```text
ZOTERO_API_KEY
ZOTERO_LIBRARY_ID
```

推荐将它们放在用户自己的 `~/.codex/.env` 中：

```dotenv
ZOTERO_API_KEY=YOUR_ZOTERO_API_KEY
ZOTERO_LIBRARY_ID=YOUR_ZOTERO_LIBRARY_ID
```

示例中的值只是占位符，请替换为你自己的凭证。不要提交真实 `.env`，不要把 API Key 写进 `AGENTS.md`，也不要把 API Key 提交到 GitHub。

## 4. 配置 AGENTS.md

将 `AGENTS.example.md` 复制为 `AGENTS.md`：

```powershell
Copy-Item ".\AGENTS.example.md" ".\AGENTS.md"
```

然后可以按自己的需要修改：

- 默认语言
- Obsidian 目录
- 标签规则
- 输出偏好

请保留 Zotero 来源优先、标签验证和原始元数据保护等核心规则。

## 5. 安装 paper-reader Skill

将 `skills\paper-reader` 复制到 `.agents\skills\paper-reader`：

```powershell
New-Item -ItemType Directory -Path ".\.agents\skills" -Force
Copy-Item ".\skills\paper-reader" ".\.agents\skills\paper-reader" -Recurse -Force
```

复制后应能看到 `.agents\skills\paper-reader\SKILL.md` 及其 `references`、`templates` 目录。

## 6. Zotero CLI Skill

本项目依赖 `zotero-cli` 与对应 Skill。请根据 `zotero-cli` 自身的安装方式完成安装，不要直接套用未经确认的安装命令。

安装完成后，应确认以下命令能够正常运行：

```powershell
zotero-cli --help
zotero-cli search "<keyword>" --limit 20
```

如果搜索命令需要认证或配置，请先按照 `zotero-cli` 的说明完成配置，再继续后续步骤。

## 7. 配置 Obsidian

可以将 `vault-template` 作为 Obsidian Vault 的目录模板，或将其中的目录复制到已有 Vault。

默认目录包括：

```text
论文精读/
跨文献综合/
研究方向/
选题/
```

其中，论文精读目录还可以保存单篇论文、方法卡片和兴趣反馈。Obsidian 不是强制依赖，普通 Markdown 编辑器也可以打开这些文件。

## 8. 测试 Zotero Work Bridge

`tools/zotero-work.ps1` 用于 ChatGPT Work 环境访问 Zotero Cloud。使用一个在自己 Zotero 库中实际存在的条目 Key 进行只读测试：

```powershell
powershell -ExecutionPolicy Bypass -File ".\tools\zotero-work.ps1" --json get metadata ITEM_KEY
```

请将 `ITEM_KEY` 替换为你自己的 Zotero 条目 Key。不要将真实 Item Key 写入公开文档、示例或提交记录。

脚本负责读取用户自己的凭证并调用 Zotero Cloud，不应把 API Key 输出到终端。

## 9. 测试论文检索

使用标题中的关键词进行检索：

```powershell
zotero-cli search "<paper title keywords>" --limit 20
```

确认以下三点：

- 可以找到目标论文。
- 可以获得对应的 Item Key。
- 可以读取该条目的 metadata。

如果没有找到论文，先尝试更短的标题片段、核心名词或作者信息，不要立即重复下载已有 Zotero 附件。

## 10. 开始使用

准备完成后，可以使用以下自然语言命令：

- `快速筛读《论文标题》`
- `精读并保存这篇论文`
- `拆解并保存这篇论文的方法`
- `综合分析这些论文`
- `分析我的研究方向`
- `生成一作候选选题`

典型流程是：待筛读 → `scan` → 待精读 → `deep-read` → 已精读 → `method` / `synthesis` → `direction` → `topic`。

## 11. 常见问题

以下问题的详细排查说明后续见 [`docs/troubleshooting.md`](troubleshooting.md)：

- Zotero 搜不到论文
- ChatGPT Work 读取不到 Zotero 环境变量
- 中文标签乱码
- PDF 解析失败

遇到问题时，请先保留实际命令、错误信息和当前工作模式，避免在日志中暴露凭证。

## 12. 安全提醒

绝对不要提交以下内容：

- `.env`
- `auth.json`
- API Key
- Zotero Library 私密信息
- 版权受限 PDF
- 私人 Obsidian 笔记

提交前请检查待提交文件，确认其中没有凭证、用户名、私人路径、真实 Zotero Item Key 或个人论文资料。
