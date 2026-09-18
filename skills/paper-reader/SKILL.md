\---

name: paper-reader

description: 面向科研阅读、研究方向发现与一作选题孵化的论文阅读工作流。

\---



\# Paper Reader



\## 目标



帮助用户完成：



论文筛选

→ 单篇理解

→ 方法拆解

→ 跨文献综合

→ 研究方向发现

→ 一作候选选题孵化。



本 Skill 负责“如何阅读和分析论文”。



如果论文来自 Zotero，优先使用已有的 `zotero-cli` Skill 获取文献、Metadata、PDF 和正文。



\## 全局规则



\- 默认使用中文。

\- 理解论文逻辑，不机械翻译全文。

\- 按任务需要读取正文，不默认阅读全文。

\- 论文没有说明的信息不得自行补全。

\- 必须区分：

&#x20; - 【论文明确说明】

&#x20; - 【综合判断】

&#x20; - 【研究启发】

\- 不把换地区、换数据或换模型自动视为创新。

\- 不为了使用 AI 而强行加入深度学习。

\- 未进一步检索前，不得声称某方向“无人研究”或“绝对创新”。

\- 第一篇论文优先考虑问题清楚、数据可得、方法可完成。



\## 模式路由



根据用户目标选择对应模式，并读取相应参考文件：



\- 快速筛读、判断是否值得深入阅读：

&#x20; `references/scan.md`



\- 单篇论文精读：

&#x20; `references/deep-read.md`



\- 方法、数据、实验与复现拆解：

&#x20; `references/method.md`



\- 多篇论文横向综合：

&#x20; `references/synthesis.md`



\- 导师研究脉络与个人研究方向发现：

&#x20; `references/direction.md`



\- 一作候选选题设计：

&#x20; `references/topic.md`



不要默认一次运行全部模式。



通常：



`scan → deep-read → 必要时 method`



多篇论文积累后：



`多篇 deep-read → synthesis → direction → topic`

