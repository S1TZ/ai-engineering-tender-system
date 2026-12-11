<#
.SYNOPSIS
AI 工程招投标系统 - Windows 一键安装

.DESCRIPTION
把 5 个已验证 Skill 安装到 WorkBuddy，初始化工作目录与 Python 环境，并做安装后自检。
可重复运行；已存在的 Skill 先自动备份，不会直接覆盖丢失。

如果 Windows 提示脚本被阻止，右键"一键安装.bat" → 以管理员身份运行，
或在 PowerShell 中执行： powershell -ExecutionPolicy Bypass -File install.ps1
#>
#Requires -Version 5.1

param(
  [string]$SkillsDir,
  [string]$WorkspaceDir
)

$ErrorActionPreference = 'Stop'

$RepoRoot    = Split-Path -Parent $MyInvocation.MyCommand.Path
$SkillsSrc   = Join-Path $RepoRoot 'vendor\skills'
$SkillsDst   = if ($SkillsDir) { $SkillsDir } else { Join-Path $HOME '.workbuddy\skills' }
$Workspace   = if ($WorkspaceDir) { $WorkspaceDir } elseif ($env:TENDER_WORKSPACE) { $env:TENDER_WORKSPACE } else { Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'AI工程招投标工作区' }
$ReqFile     = Join-Path $RepoRoot 'requirements.txt'
$SkillNames  = @(
  'collect-bid-notices',
  'browser-skill',
  'engineering-bid-assistant',
  'tender-writing-suite',
  'ai-engineering-tender-orchestrator'
)
$SubDirs = @(
  '01_项目发现','02_待投标项目','03_招标公告','04_招标文件','05_项目分析',
  '06_企业资料库','07_评分响应矩阵','08_投标文件初稿','09_最终投标文件',
  '10_审核报告','11_递交记录','12_中标跟踪','logs'
)

function Log  { param([string]$m) Write-Host ('[安装] ' + $m) -ForegroundColor Cyan }
function OK   { param([string]$m) Write-Host ('[ OK ] ' + $m) -ForegroundColor Green }
function Warn { param([string]$m) Write-Host ('[注意] ' + $m) -ForegroundColor Yellow }
function Fail { param([string]$m) Write-Host ('[失败] ' + $m) -ForegroundColor Red; exit 1 }

Write-Host ''
Write-Host '==================================================' -ForegroundColor Magenta
Write-Host '  AI 工程招投标系统  ·  一键安装' -ForegroundColor Magenta
Write-Host '==================================================' -ForegroundColor Magenta
Write-Host ''
Log ('Skill 安装位置：' + $SkillsDst)
Log ('工作目录：' + $Workspace)
Write-Host ''

# ── 1/6 源包完整性 ───────────────────────────────────────────
Log '步骤 1/6：检查安装包完整性'
if (-not (Test-Path $SkillsSrc)) { Fail ('找不到安装包目录：' + $SkillsSrc + '。请确认压缩包已完整解压后重试。') }
foreach ($n in $SkillNames) {
  $manifest = Join-Path (Join-Path $SkillsSrc $n) 'SKILL.md'
  if (-not (Test-Path $manifest)) { Fail ('安装包缺少 ' + $n + '\SKILL.md，请重新下载完整压缩包。') }
}
OK '5 个 Skill 安装包齐全'

# ── 2/6 安装 Skill ────────────────────────────────────────────
Log '步骤 2/6：安装 5 个 Skill 到 WorkBuddy'
New-Item -ItemType Directory -Force -Path $SkillsDst | Out-Null
foreach ($n in $SkillNames) {
  $src = Join-Path $SkillsSrc $n
  $dst = Join-Path $SkillsDst $n
  if (Test-Path $dst) {
    $bak = $dst + '.bak_' + (Get-Date -Format 'yyyyMMdd_HHmmss')
    try {
      Move-Item -Path $dst -Destination $bak -Force
      Warn ($n + ' 旧版本已备份到：' + $bak)
    } catch {
      Warn ($n + ' 备份失败，跳过以防覆盖：' + $_.Exception.Message)
      continue
    }
  }
  Copy-Item -Path $src -Destination $dst -Recurse -Force
  OK ($n + ' 已安装')
}

# ── 3/6 工作目录 ──────────────────────────────────────────────
Log '步骤 3/6：初始化工作目录'
foreach ($d in $SubDirs) {
  New-Item -ItemType Directory -Force -Path (Join-Path $Workspace $d) | Out-Null
}
OK ('工作目录就绪：' + $Workspace)

# ── 4/6 Python 环境（可选但推荐） ─────────────────────────────
Log '步骤 4/6：准备 Python 运行环境（用于生成 Word 标书）'
$pyCmd = $null
foreach ($c in @('py', 'python', 'python3')) {
  $found = Get-Command $c -ErrorAction SilentlyContinue
  if (-not $found) { continue }
  try {
    $ver = & $found.Source --version 2>&1
    if ("$ver" -match 'Python 3') { $pyCmd = $found.Source; break }
  } catch { continue }
}
if (-not $pyCmd) {
  Warn '未检测到 Python 3，已跳过依赖安装。'
  Write-Host '     生成 Word 标书前，请先安装 Python 3.10+（python.org/downloads），'
  Write-Host '     安装时勾选 "Add Python to PATH"，然后重新双击本脚本即可。'
} else {
  try {
    $venv   = Join-Path $Workspace '.venv'
    $venvPy = Join-Path $venv 'Scripts\python.exe'
    if (-not (Test-Path $venvPy)) {
      Log '创建虚拟环境...'
      & $pyCmd -m venv $venv
    }
    if (-not (Test-Path $venvPy)) { throw '虚拟环境创建失败' }
    Log '安装 Python 依赖（默认源优先，失败自动试清华镜像）...'
    & $venvPy -m pip install --disable-pip-version-check --quiet -r $ReqFile 2>$null
    if ($LASTEXITCODE -ne 0) {
      Write-Host '     默认源未命中，正在尝试清华镜像（可能需要几十秒）...'
      & $venvPy -m pip install --disable-pip-version-check --quiet -r $ReqFile -i https://pypi.tuna.tsinghua.edu.cn/simple 2>$null
    }
    if ($LASTEXITCODE -eq 0) {
      OK 'Python 依赖安装完成'
    } else {
      Warn 'Python 依赖安装失败：生成 Word 标书前，请手动执行：'
      Write-Host ('     "' + $venvPy + '" -m pip install -r "' + $ReqFile + '"')
    }
  } catch {
    Warn ('Python 依赖安装未完成：' + $_.Exception.Message)
  }
}

# ── 5/6 采集运行环境 ──────────────────────────────────────────
Log '步骤 5/6：检查公告采集运行环境'
$node = Get-Command node -ErrorAction SilentlyContinue
if ($node) {
  $nodeVer = & $node.Source --version 2>$null
  OK ('Node.js 已安装：' + $nodeVer + '（公告直采脚本需要）')
} else {
  Warn '未检测到 Node.js：公告直采脚本无法运行。'
  Write-Host '     请到 nodejs.org 下载 LTS 版安装（一路下一步即可），然后重跑本脚本。'
}
$bsk = Get-Command bsk -ErrorAction SilentlyContinue
if ($bsk) {
  OK 'bsk 已安装（登录后下载附件可用）'
} else {
  Warn 'bsk 未安装。只有"需要登录平台下载招标文件附件"时才用到，不影响找公告。'
  Write-Host '     需要时在 PowerShell 执行：'
  Write-Host '     irm https://raw.githubusercontent.com/Tencent/BrowserSkill/main/install.ps1 | iex'
  Write-Host '     装完再到 Edge / Chrome 扩展商店安装 WorkBuddy 浏览器扩展。'
}

# ── 6/6 自检 ──────────────────────────────────────────────────
Log '步骤 6/6：安装后自检'
$check = Join-Path $RepoRoot 'check.ps1'
if (Test-Path $check) {
  & $check -SkillsDir $SkillsDst -WorkspaceDir $Workspace
} else {
  $miss = @()
  foreach ($n in $SkillNames) {
    if (-not (Test-Path (Join-Path (Join-Path $SkillsDst $n) 'SKILL.md'))) { $miss += $n }
  }
  if ($miss.Count -eq 0) { OK '自检通过：5 个 Skill 全部就位' } else { Warn ('自检发现缺失：' + ($miss -join ', ')) }
}

Write-Host ''
Write-Host '==================================================' -ForegroundColor Green
Write-Host '  安装完成！' -ForegroundColor Green
Write-Host '==================================================' -ForegroundColor Green
Write-Host ''
Write-Host '接下来只做两件事：'
Write-Host '  1) 重启 WorkBuddy，让新 Skill 生效'
Write-Host '  2) 在对话里说一句：帮我找项目'
Write-Host ''
Write-Host ('工作目录：' + $Workspace)
Write-Host '更多用法与常见问题见 README.md'
Write-Host ''
