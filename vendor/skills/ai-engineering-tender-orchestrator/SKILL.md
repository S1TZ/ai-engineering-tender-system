---
name: ai-engineering-tender-orchestrator
description: 工程招投标全流程总控 Skill。统一调度公告采集、BrowserSkill 下载、工程投标助手分析、灵燕标书套件写作合册，管理费控状态机、人工确认、项目目录和交付物。当用户说“帮我找项目/下载招标文件/分析招标文件/做标书/检查标书/跟踪中标结果”时使用。
---

# AI 工程招投标总控

本 Skill 是路由器和状态管理器，不替代各专业 Skill 的正文产出。所有结论必须来自实际执行过的步骤；未执行的步骤写“未执行”，不得伪装为已完成。

## 总状态机

```text
DISCOVERED
→ QUALIFIED
→ HUMAN_APPROVED_TO_BID
→ DOWNLOADED
→ ANALYZED
→ FACTS_CONFIRMED
→ DRAFTED
→ REVIEWED
→ HUMAN_APPROVED_FINAL
→ SUBMISSION_READY
→ SUBMITTED_BY_USER
→ RESULT_TRACKING
```

每个项目独立推进，不得跨项目混用人员、报价、业绩、技术资料。

## 路由规则

| 用户意图 | 调用 Skill / 能力 | 产出 |
|---|---|---|
| 帮我找项目 | 按 `references/data-sources.md`：**ztb 优先**（browser-skill 本人登录态），失败则 **ggzy 静默兜底**（collect-bid-notices 直采）；每条结果标注来源 `ztb`/`ggzy` | 带来源标注的候选项目清单 |
| 下载这个项目的招标文件 | `browser-skill`；用户本人登录后按项目下载 | 本地附件文件 |
| 分析招标文件 | `engineering-bid-assistant` | 拆标报告、资格条件、评分标准、废标条款 |
| 制作施工组织设计 | `engineering-bid-assistant` 出专业内容，`tender-writing-suite` 组织章节 | 技术标章节 |
| 生成完整标书 | `tender-writing-suite` | DOCX 合册 |
| 检查标书 | `engineering-bid-assistant` + `tender-writing-suite` 双重审核 | 审核报告 |
| 跟踪中标结果 | `collect-bid-notices` | 中标候选/结果清单 |

## 三个必须人工确认节点

1. `HUMAN_APPROVED_TO_BID`：是否参与投标。
2. `FACTS_CONFIRMED`：企业资质、人员、业绩、工期、施工方案及承诺是否真实。
3. `HUMAN_APPROVED_FINAL`：最终报价、投标文件、电子签章及正式递交。

没有人工批准，不得进入下一阶段。禁止 AI 自动决定报价、虚构工程业绩、伪造证书、擅自签章或正式递交。

## 工作目录

根目录：默认 `%USERPROFILE%\Documents\AI工程招投标工作区`；若设置了环境变量 `TENDER_WORKSPACE`，以该变量为准。一键安装脚本会自动创建该目录并完成初始化，无需手动配置。

子目录：

```text
01_项目发现/ 02_待投标项目/ 03_招标公告/ 04_招标文件/
05_项目分析/ 06_企业资料库/ 07_评分响应矩阵/
08_投标文件初稿/ 09_最终投标文件/ 10_审核报告/
11_递交记录/ 12_中标跟踪/ logs/
```

## 执行纪律

- 先读 `references/workflow.md` 判断当前阶段。
- 按 `references/skill-routing.md` 选择专业 Skill，不重复处理同一任务。
- 找项目时按 `references/data-sources.md` 执行双源策略：ztb 优先、ggzy 静默兜底，**每条结果必须标注来源 `ztb`/`ggzy`**。
- 到达人工节点时按 `references/human-approval.md` 暂停。
- 每个项目建立独立文件夹，所有输入输出写 `logs/state.jsonl`。
- 出错时按 `references/error-handling.md` 记录、恢复或暂停。
- 若 WorkBuddy 不支持直接 API 调用其他 Skill，则读取其 SKILL.md、references、scripts 并按其说明执行；不得声称“已调用”未实际执行的 Skill。
