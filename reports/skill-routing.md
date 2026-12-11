# Skill 路由说明

总控 Skill：`ai-engineering-tender-orchestrator`

## 路由表

| 用户说 | 路由到 | 主责边界 |
|---|---|---|
| 帮我找项目 | `collect-bid-notices` / 公开 API 采集 | 只采公开公告，保留来源与状态 |
| 下载这个项目的招标文件 | `browser-skill` | 用户本人登录；按项目下载公开允许附件 |
| 分析招标文件 | `engineering-bid-assistant` | 拆标、资格条件、评分标准、废标条款 |
| 制作施工组织设计 | `engineering-bid-assistant` → `tender-writing-suite` | 前者出专业内容，后者组织章节 |
| 生成完整标书 | `tender-writing-suite` | DOCX 合册、编号、目录、脱敏 |
| 检查标书 | `engineering-bid-assistant` + `tender-writing-suite` | 专业审核 + 一致性/文档校验 |
| 跟踪中标结果 | `collect-bid-notices` | 中标候选/结果公开查询 |

## 冲突规则

- 同一任务只有一个主责 Skill。
- 工程投标助手与灵燕套件同时参与时，前者负责工程内容，后者负责文档生产。
- BrowserSkill 与内置 browser-use 不并行驱动同一浏览器。
- WorkBuddy 不支持直接 API 调用其他 Skill 时，按各 SKILL.md/references/scripts 执行，不声称已调用未执行的 Skill。
