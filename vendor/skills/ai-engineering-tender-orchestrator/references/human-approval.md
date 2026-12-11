# 人工确认节点

## 节点一：是否投标

- 阶段：`QUALIFIED → HUMAN_APPROVED_TO_BID`
- 提供：候选项目清单、符合/不符合原因、风险提示。
- 必须用户明确回复“同意投标”或项目级确认。
- 未确认：停在 `QUALIFIED`。

## 节点二：事实真实性

- 阶段：`ANALYZED → FACTS_CONFIRMED`
- 提供：企业资质、人员证书、类似业绩、工期承诺、施工方案要点。
- 必须用户逐项确认真实、有效、可用于本项目。
- 未确认：停在 `ANALYZED`，不得生成正式承诺。

## 节点三：最终文件与递交

- 阶段：`REVIEWED → HUMAN_APPROVED_FINAL → SUBMISSION_READY`
- 提供：最终报价、完整投标文件、核验清单、电子签章提醒。
- 必须用户确认最终报价、文件内容、签章与递交。
- AI 不自动报价、不自动签章、不自动递交。

## 登录前提（非独节点，进入 DOWNLOADED 前检查）

- 触发：完整招标文件/附件只在平台登录后可下载时。
- 必须提示用户本人在 browser-skill 的浏览器里登录平台；AI 不代登录、不绕过验证码/CA/付费。
- 公开公告采集（ggzy 公开接口）不涉及登录，不要误报为需要登录。
- 用户未登录且无法通过公开附件取得完整文件时：停在 `HUMAN_APPROVED_TO_BID`，不得伪造"已下载"。

## 记录格式

每次确认写入 `logs/approvals.jsonl`：

```json
{"project_id":"...","node":"HUMAN_APPROVED_TO_BID","decision":"approve","operator":"user","time":"...","note":""}
```
