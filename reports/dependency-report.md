# 依赖报告

日期：2026-12-11

## 系统环境

- OS：Windows 11，10.0.26200
- WorkBuddy：5.12.3
- Node.js：v22.23.4
- npm：10.9.9
- Python：3.13.14
- pip：26.1.2
- Git：2.55.0.windows.3
- SkillHub CLI：2026.8.5
- bsk CLI：0.6.0
- 浏览器：Edge x86 已安装；Chrome 常见路径未找到

## Python 隔离环境

路径：`C:\Users\nero8\Documents\AI工程招投标工作区\.venv`

已安装依赖：

```text
python-docx>=0.8.11
docxcompose>=1.4
pypdfium2>=4.0
Pillow>=9.0
pypdf>=5.0
```

导入验证：`import docx, docxcompose, pypdfium2, PIL, pypdf` 全部 OK。

未安装的可选依赖：`matplotlib`、`mermaidx`、`tiktoken`。它们仅用于图示输出或仓库维护，不影响核心流程。

## Node 依赖

- `collect-bid-notices`：无 root package.json；主脚本仅 require Node 内置模块 `child_process, crypto, dns, fs, os, path, zlib`。
- 自检 `node scripts/self-test.cjs` 通过 123/123。

## 浏览器依赖

- BrowserSkill 需要 Edge/Chrome 扩展；已由用户手动安装 Edge 扩展。
- `bsk doctor` 全通过，扩展连接 1 个浏览器。

## 网络与仓库

- GitHub 连接器创建仓库返回 403（权限不足），改用用户提供的 PAT 创建仓库；PAT 未写入文件。
- 仓库：`https://github.com/S1TZ/ai-engineering-tender-system`（公开）。
