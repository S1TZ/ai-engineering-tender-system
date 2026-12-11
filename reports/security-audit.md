# 安全审计报告

日期：2026-12-11

## 审计范围

四个外部项目的 LICENSE、README、SKILL.md、安装脚本、网络请求声明、依赖；本机已装 Skill 与浏览器连接。

## 许可证

| 项目 | LICENSE |
|---|---|
| gugug168/bid-collect-skill | MIT, 2026 gugug168 |
| Tencent/BrowserSkill | MIT, 2026 Tencent |
| joychin/tender-writing-suite | MIT, 2026 LingYan |
| 本地 engineering-bid-assistant | 未单独审计 LICENSE；按既有 Skill 保留 |

## 网络与外部请求

- `bid-collect-skill`：self-test 含 `example.invalid` 测试数据及若干真实政府站点 URL 作为测试样本；主采集脚本仅用 Node 内置模块，未发现隐藏回传端点。
- `BrowserSkill`：安装脚本只从 GitHub Releases 下载 CLI；README 声明扩展通过 WSS 连接本地/远端 daemon。未绕过验证码、CA 或平台授权。
- `tender-writing-suite`：README 与脚本声明纯本地运行、零网络请求。
- 本次审计与安装过程：只做只读 HTTP、官方脚本自检、官方安装命令；未修改任何网站数据。

## 凭据处理

- 用户提供的 GitHub PAT 仅用于一次临时环境变量创建仓库。
- PAT 未写入任何文件、未出现在报告、未推送到 GitHub。
- 后续若推送代码，使用临时环境变量；不持久化 token。

## 人工节点与禁止事项

总控 Skill 固化三个必须人工确认节点：

1. 是否投标；
2. 企业资质/人员/业绩/工期/承诺真实性；
3. 最终报价、投标文件、电子签章与正式递交。

明确禁止：AI 自动报价、虚构业绩、伪造证书、擅自签章、正式递交。

## 风险与残余问题

- `tender-writing-suite` 官方 self_check 有 1 个 token-gate 警告，不影响 ZIP 构建和脚本烟测，但完整标书生产仍需在真实项目中验收。
- BrowserSkill 与 WorkBuddy 内置 browser-use 均提供浏览器控制；总控 Skill 中已规定不并行驱动同一浏览器。
- 登录后 ztb 内部采集仍必须由用户本人登录，不代扫码、不代验证码、不代 CA。
