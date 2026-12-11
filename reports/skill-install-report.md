# Skill 安装报告

日期：2026-12-11  
状态：第一阶段环境审计、第二阶段安装、Skill 单体验证均已完成；端到端测试见 `end-to-end-test-report.md`。

## 已安装 / 已保留

| Skill | 目录 | 来源 | 安装结果 | 验证结果 |
|---|---|---|---|---|
| collect-bid-notices | `~/.workbuddy/skills/collect-bid-notices` | GitHub gugug168/bid-collect-skill | 已安装 | 安装后再跑 `node scripts/self-test.cjs`：123/123 passed |
| browser-skill | `~/.workbuddy/skills/browser-skill` | GitHub Tencent/BrowserSkill | 已安装 | `bsk doctor` 全通过；Edge 扩展 1 个已连接；example.com 读取与会话清理通过 |
| engineering-bid-assistant | `~/.workbuddy/skills/engineering-bid-assistant` | 用户原有版本 | 按用户选择保留 | SKILL.md 存在，frontmatter 存在；未运行完整业务测试 |
| tender-writing-suite | `~/.workbuddy/skills/tender-writing-suite` | GitHub joychin/tender-writing-suite v2.8.1 扁平包 | 已安装 | 10 个脚本 `--help` 全部 OK；官方 self_check 有 1 token-gate 警告，见下 |
| ai-engineering-tender-orchestrator | `~/.workbuddy/skills/ai-engineering-tender-orchestrator` | 本次创建 | 已创建 | SKILL.md + 5 份 references 完整；路由与状态日志仿真通过 |

## 未安装

- SkillHub 的 `@user_e17c9624/engineering-bid-assistant`：按用户选择“保留现有版本”，未安装，未覆盖用户文件。

## 已知警告

- `tender-writing-suite` 官方 `listing/self_check.py` 报 1 项未通过：`tender-docx/SKILL.md` 正文约 5198 tokens，超过 5000 上限。官方 `listing/build_package.py` 构建成功，生成 `tender-writing-suite-2.8.1.zip`；安装后脚本烟测全部通过。该警告未修复，因为修改第三方 Skill 正文不在本次授权范围内；后续如要修复，应把细节下沉到 references。

## 浏览器连接

- `bsk 0.6.0`，daemon 由受管后台任务运行。
- Edge 浏览器版本 158.0.0.0，扩展 0.6.0。
- `bsk doctor`：所有检查 ok，无 fail。
- 测试会话 `fnou` 已 navigate → observe → stop，会话列表为空。
