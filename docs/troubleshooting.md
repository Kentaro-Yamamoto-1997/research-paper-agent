# Troubleshooting

本文默认使用中文说明，命令保持英文。排错时请先保留实际命令和错误原文，并避免输出凭证或私人路径。

## 1. Zotero 明明有论文，但 zotero-cli 搜不到

优先使用短标题片段检索：

```powershell
zotero-cli search "<短标题片段>" --limit 20
```

建议按以下顺序尝试：

1. 标题前部 4～8 个连续词。
2. 更短标题片段。
3. 核心名词。
4. 第一作者姓氏。
5. 年份。
6. DOI 或文章号。

不要把超长完整英文标题作为唯一检索词，也不要默认使用 semantic search。不要一搜不到就去网页下载；Zotero 中已有 PDF 时，优先使用 Zotero 原文。

## 2. ChatGPT Work 读取不到 ZOTERO_API_KEY / ZOTERO_LIBRARY_ID

这是 Work 运行环境与本地 shell 环境不同导致的常见情况。本项目推荐通过 `.\tools\zotero-work.ps1` 访问 Zotero Cloud：

```powershell
powershell -ExecutionPolicy Bypass -File ".\tools\zotero-work.ps1" --json get metadata ITEM_KEY
```

请将 `ITEM_KEY` 替换为自己 Zotero 库中实际存在的条目 Key。不要要求用户把真实 API Key 写进 `AGENTS.md`，也不要在对话或日志中回显凭证。

## 3. Zotero 提示 local-only / 无法写标签

全局 `ZOTERO_LOCAL=true` 只表示默认本地读取，不代表 Zotero 永久只读。在 ChatGPT Work 中，应通过 `zotero-work.ps1` 进行 Zotero Cloud 写入。

不要因为 local-only 就判断 API 权限失效。先确认包装脚本调用、凭证加载和云端 metadata 读取是否正常；标签写入后必须再次从云端读取 metadata 验证。

## 4. 中文 Zotero 标签显示乱码

乱码可能只是终端编码问题，不一定是 Zotero 云端数据损坏。本项目包装脚本会设置：

```powershell
$env:PYTHONUTF8 = '1'
$env:PYTHONIOENCODING = 'utf-8'
```

并设置 PowerShell UTF-8 输入输出。排查时必须从云端重新读取 metadata，验证真实标签内容；不要看到乱码就直接删除标签。

## 5. Zotero 标签写入成功，但 Desktop 看不到

`zotero-work.ps1` 写入的是 Zotero Cloud。请在 Zotero Desktop 中：

1. 点击同步。
2. 选中论文。
3. 打开右侧标签面板。

普通标签不会默认直接显示在标题文字后。

## 6. Zotero Saved Search 数量不更新

确认论文真实存在以下状态标签之一：

```text
状态-待筛读
状态-待精读
状态-已精读
状态-暂缓
状态-略过
```

同时确保同一论文只有一个 `状态-*` 标签。必要时同步 Zotero Desktop，再重新打开或刷新 Saved Search。

## 7. PDF outline 提取失败 / PyMuPDF 缺失

可能出现类似错误：

```text
PyMuPDF (fitz) is required
```

不要编造安装命令。请根据 `zotero-cli` 或 `zotero-mcp` 自身文档补充 PDF 依赖。即使 outline 提取失败，只要 `read` 可以正常读取正文，`paper-reader` 仍可继续工作。

## 8. PDF read 出现 UnicodeEncodeError

这通常与终端编码有关。可以在 PowerShell 临时启用 UTF-8：

```powershell
$env:PYTHONUTF8 = '1'
$env:PYTHONIOENCODING = 'utf-8'
[Console]::InputEncoding = [System.Text.UTF8Encoding]::new()
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new()
$OutputEncoding = [System.Text.UTF8Encoding]::new()
```

不要把这类错误误判成 PDF 损坏。重新读取时仍应记录实际输出范围和失败位置。

## 9. PDF 解析慢

默认链路是：

```text
Zotero PDF → zotero-cli → paper-reader
```

只有出现以下情况时，才建议考虑 MinerU：

- 双栏错序严重。
- 表格或公式解析较差。
- PDF 抽取失败。
- 同一 PDF 被频繁重复读取。
- 单篇解析长期明显偏慢。

MinerU 当前是可选增强层，不是核心依赖。

## 10. Codex 显示 custom / PROXY_MANAGED / 401

这通常是旧自定义 provider 或 auth 配置残留的表现。建议检查以下配置文件：

```text
~/.codex/config.toml
~/.codex/auth.json
~/.codex/.env
```

检查是否包含以下残留配置：

```text
model_provider = "custom"
PROXY_MANAGED
旧 base_url
旧自定义模型配置
```

修改前先备份配置文件。不要在文档、日志或 issue 中提供任何真实 API Key；如果需要清理旧配置，请先确认当前应用实际使用的配置来源。

## 11. AGENTS.md 修改后没有立即生效

旧任务可能仍使用启动时加载的规则。建议：

- 保存 `AGENTS.md`。
- 新建 Codex 或 Work 任务。
- 必要时重启应用。

不要因此反复重写相同规则。

## 12. Obsidian 没看到新笔记

检查以下事项：

- Markdown 是否真的写入 Vault 对应目录。
- Obsidian Vault 是否指向正确目录。
- 文件名是否符合 `年份-中文短标题.md`。

Obsidian 只是读取 Markdown 文件，不要求必须通过 MCP 写入。可以先在文件系统中确认文件存在、内容完整且路径正确。

## 13. 方法卡片和单篇论文笔记有什么区别

单篇论文笔记保存整篇 `deep-read` 结果，覆盖研究问题、数据、方法、结果和局限。

方法卡片只保存跨论文可复用的方法知识，例如数据处理、实验设计、关键参数和适用条件。不要为每篇论文机械创建方法卡片，也不要用方法卡片重复整篇论文摘要。

## 14. 状态标签逻辑

标准状态流转如下：

```text
状态-待筛读
  → scan
状态-待精读 / 状态-暂缓 / 状态-略过

状态-待精读
  → deep-read + 保存
状态-已精读

method 成功保存方法卡片
  → 保留 状态-已精读
  → 增加 处理-方法已拆
```

同一论文只能拥有一个 `状态-*` 标签。切换状态时先移除旧状态，再添加目标状态；每次写入后从云端重新读取 metadata 验证。

## 15. 安全排查

不要把以下内容提交到 GitHub：

- `.env`
- `auth.json`
- API Key
- Library ID
- 私人 Zotero URL
- 版权受限 PDF
- 私人 Obsidian 笔记
- 本机绝对路径

如果问题仍未解决，请先记录：

- 操作系统。
- 使用的是 Codex CLI 还是 ChatGPT Work。
- `zotero-cli` 实际执行命令。
- 错误原文。
- 是否可以正常执行 `zotero-cli --help`。
