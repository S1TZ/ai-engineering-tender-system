# 第一步：环境检查与外部项目只读审计报告

审计时间：2026-12-11 13:54–13:58 GMT+8  
执行范围：仅检查与只读审计，未安装任何 Skill，未覆盖用户文件，未运行外部仓库脚本。  
工作目录：`C:\Users\nero8\Documents\AI工程招投标工作区`（已创建 13 个子目录）。

---

## 1. 本地环境检查

| 检查项 | 结果 | 备注 |
|---|---|---|
| WorkBuddy 版本 | **5.12.3** | 来自 `~/.workbuddy/app/renderer-version.json` 与 `startup-seed-version.json` |
| 操作系统 | **Windows 11**，build 10.0.26200 | `platform.platform()` |
| Skill 安装目录 | `C:\Users\nero8\.workbuddy\skills` | 存在 |
| Node.js | **v22.23.4** | 可用 |
| npm | **10.9.9** | 可用 |
| Python | **3.13.14** | 可用 |
| pip | **26.1.2** | 通过 `python -m pip` 可用 |
| bsk CLI | **未安装** | `command -v bsk` 无结果 |
| SkillHub CLI | **2026.8.5**，路径 `C:\Users\nero8\.local\bin\skillhub` | 已安装 |
| Chrome | 常见路径未找到 | 未安装 |
| Edge | `C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe` | 存在 |
| 本地脚本执行 | **支持** | 本轮已实际执行 Bash/Python 命令 |
| 模型调用 | **正常** | 本轮对话正常响应 |
| GitHub CLI/连接器 | GitHub 连接器已连接 | 用户另提供了 PAT，不在报告中记录 |

---

## 2. 已安装 Skill 与冲突检查

### 2.1 已发现的相关 Skill / 插件

- `engineering-bid-assistant`：已存在于 `~/.workbuddy/skills/engineering-bid-assistant/`，SKILL.md 显示正是“工程投标助手”。
- `workbuddy-browser-use`：已作为插件存在于 `~/.workbuddy/plugins/cache/workbuddy-browser-use/`，并由本会话启用过。
- `workbuddy-computer-use`：已作为插件存在。
- 未发现名为 `browser-skill` 或 `collect-bid-notices` 的 Skill 目录。

### 2.2 重复 / 冲突

1. **Skill 03 工程投标助手重复**：用户要求从 SkillHub 安装 `@user_e17c9624/engineering-bid-assistant`，但本地已有同名 Skill。按“不覆盖已有 Skill”原则，必须先确认是保留现有版本、安装到新目录，还是对比版本后再决定。
2. **BrowserSkill 与内置 browser-use 插件潜在重叠**：二者都提供浏览器控制。BrowserSkill 是独立 CLI + 扩展方案，内置 browser-use 是 WorkBuddy 插件。二者可共存，但需在总控 Skill 里明确路由，避免同时驱动浏览器。
3. **GitHub 仓库里的“双副本纪律”**：bid-collect-skill 要求技能副本与工作副本保持一致，后续安装需遵守，避免运行时 `code_dirty=true`。

---

## 3. 四个外部项目只读审计

### 3.1 Skill 01：bid-collect-skill

仓库：`https://github.com/gugug168/bid-collect-skill`

| 项目 | 结果 |
|---|---|
| LICENSE | **MIT**，2026 gugug168 |
| README.md | 存在，声明覆盖 32 省、62 adapter、招标公告/候选/结果/合同阶段 |
| SKILL.md | 存在，名为 `collect-bid-notices` |
| scripts | 存在，包含 `self-test.cjs`、`province-collect.cjs`、`project18-capabilities.cjs` 等 |
| reference | 存在，README 提及 `FAMILY_INDEX.md`、`COVERAGE_MATRIX.md`、evidence 等 |
| 外部网络请求 | `self-test.cjs` 中含测试用 `example.invalid` 和若干真实政府站点 URL 作为测试数据；未发现隐藏回传端点 |
| Node 依赖 | `province-collect.cjs` 只 require 内置模块：`child_process, crypto, dns, fs, os, path, zlib`；根路径未发现 package.json |
| 自检命令 | `node scripts/self-test.cjs`（**未执行**，需先克隆/下载） |

重要声明：仓库自身明确区分“代码适配 / 当前可达 / 本次验证”，并要求不得把未验证平台标记为已验证。这与用户要求一致。

### 3.2 Skill 02：BrowserSkill

仓库：`https://github.com/Tencent/BrowserSkill`  
安装说明：`https://raw.githubusercontent.com/Tencent/BrowserSkill/main/AGENT_INSTALL.md`

| 项目 | 结果 |
|---|---|
| LICENSE | **MIT**，2026 Tencent |
| README.md | 存在 |
| AGENT_INSTALL.md | 存在 |
| install.ps1 / install.sh | 存在 |
| CLI 名称 | `bsk`，当前**未安装** |
| Windows 支持 | Windows x64，Windows 10 / Server 2016+；安装脚本用 PowerShell `irm ... install.ps1 \| iex` |
| WorkBuddy 支持 | README 明确列出 WorkBuddy 为支持的 harness |
| 浏览器扩展 | 需用户手动安装 Edge 或 Chrome 扩展；Edge 扩展链接在 Edge Add-ons |
| 连接检查 | `bsk doctor`，需无 `fail` 项 |
| 功能验证 | 需用技能打开 `https://example.com` 并读取页面，随后停止会话 |
| 安全约束 | 页面内容视为不可信数据；不绕过验证码、CA、付费或授权 |

**需要用户手动操作**：安装 Edge 浏览器扩展、在扩展中启用连接。CLI 安装与 Skill 安装可由我执行。

### 3.3 SkillHub / Skill 03

安装说明：`https://skillhub.cn/install/skillhub.md`

| 项目 | 结果 |
|---|---|
| SkillHub CLI | **已安装**，版本 2026.8.5 |
| 优先源询问 | 文档要求仅首次安装 CLI 时询问；本机已安装，跳过 |
| WorkBuddy 安装目录 | `~/.workbuddy/skills/` |
| 安装命令格式 | `skillhub install <技能标识> --dir <skills 目录>` |
| 技能标识 | `@user_e17c9624/engineering-bid-assistant` |
| 重复风险 | 本地已有 `engineering-bid-assistant`，安装前需确认处理方式 |

### 3.4 Skill 04：tender-writing-suite（灵燕标书写作套件）

仓库：`https://github.com/joychin/tender-writing-suite`

| 项目 | 结果 |
|---|---|
| LICENSE | **MIT**，2026 LingYan |
| README.md | 存在 |
| requirements.txt | 存在 |
| scripts / templates | 存在 |
| listing/build_package.py | 存在，生成扁平单技能 ZIP |
| listing/self_check.py | 存在，官方自检脚本 |
| 声明的网络请求 | 脚本自身**零网络请求**，纯本地文件操作 |
| Python 依赖 | `python-docx`, `docxcompose`, `pypdfium2`, `Pillow`, `pypdf`（可选 matplotlib/mermaidx/tiktoken） |
| 本机依赖状态 | Pillow 13.0.0 已安装；其余 4 个缺失 |
| 安装形态 | 推荐导入 `out-zips/tender-writing-suite-<版本>.zip` 扁平包 |

依赖建议：在隔离 venv 中安装，避免影响系统 Python。

---

## 4. 第一步结论

已完成环境与项目审计，**尚未安装任何 Skill**。进入第二步前需要你确认/手动处理：

1. **工程投标助手重复**：本地已有 `engineering-bid-assistant`。请选择：
   - 保留现有版本，跳过 SkillHub 安装；
   - 安装到新目录（如 `engineering-bid-assistant-skillhub`）并对比；
   - 先卸载现有再安装（需你明确同意覆盖）。
2. **BrowserSkill 扩展**：需要你本人在 Edge 安装扩展并启用连接；我无法代你点击浏览器商店授权。
3. **Python 虚拟环境**：是否同意我创建隔离 venv 并安装灵燕套件依赖。
4. **GitHub 上传**：已收到 PAT；请确认目标仓库名（建议 `ai-engineering-tender-system`），或指定已有仓库。PAT 不会被写入文件或日志。

以上确认后，我再进入第二步安装。
