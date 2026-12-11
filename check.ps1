<#
.SYNOPSIS
AI 工程招投标系统 - 安装自检

.DESCRIPTION
逐项检查 5 个 Skill、工作目录、Python 依赖与浏览器工具，输出通过/失败清单。
不修改任何文件，可随时双击"一键自检.bat"运行。
#>
#Requires -Version 5.1

param(
  [string]$SkillsDir,
  [string]$WorkspaceDir
)

# 自检脚本不因外部命令的 stderr 中断；每项单独判定通过/失败
$ErrorActionPreference = 'Continue'

$SkillsDst  = if ($SkillsDir) { $SkillsDir } else { Join-Path $HOME '.workbuddy\skills' }
$Workspace  = if ($WorkspaceDir) { $WorkspaceDir } elseif ($env:TENDER_WORKSPACE) { $env:TENDER_WORKSPACE } else { Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'AI工程招投标工作区' }
$SkillNames = @(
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

$script:pass = 0
$script:fail = 0

function P {
  param([bool]$ok, [string]$msg)
  if ($ok) { Write-Host ('  [通过] ' + $msg) -ForegroundColor Green; $script:pass++ }
  else     { Write-Host ('  [失败] ' + $msg) -ForegroundColor Red;     $script:fail++ }
}
function S {
  param([string]$msg)
  Write-Host ('  [跳过] ' + $msg) -ForegroundColor Yellow
}

Write-Host ''
Write-Host '==================================================' -ForegroundColor Magenta
Write-Host '  AI 工程招投标系统  ·  安装自检' -ForegroundColor Magenta
Write-Host '==================================================' -ForegroundColor Magenta
Write-Host ''

Write-Host '[1] Skill 安装' -ForegroundColor Cyan
foreach ($n in $SkillNames) {
  $manifest = Join-Path (Join-Path $SkillsDst $n) 'SKILL.md'
  P (Test-Path $manifest) ($n + '  →  ' + $manifest)
}

Write-Host ''
Write-Host '[2] 工作目录' -ForegroundColor Cyan
$missingDirs = @()
foreach ($d in $SubDirs) { if (-not (Test-Path (Join-Path $Workspace $d))) { $missingDirs += $d } }
P ($missingDirs.Count -eq 0) ('工作目录 13 个子目录' + $(if ($missingDirs.Count -gt 0) { '，缺失：' + ($missingDirs -join ', ') } else { ' 全部存在' }))

Write-Host ''
Write-Host '[3] Python 依赖' -ForegroundColor Cyan
$venvPy = Join-Path $Workspace '.venv\Scripts\python.exe'
if (Test-Path $venvPy) {
  # 只做 import，不 print("ok")：PowerShell 5.1 传双引号给 python -c 会被吞掉，导致 NameError
  $probe = 'import docx, docxcompose, pypdf, pypdfium2, PIL, lxml, babel, typing_extensions'
  $probeOut = & $venvPy -c $probe 2>&1
  $code = $LASTEXITCODE
  P ($code -eq 0) ('8 个依赖模块可导入' + $(if ($code -ne 0) { '：' + ($probeOut | Select-Object -Last 1) } else { '' }))
} else {
  S ('Python 虚拟环境不存在：' + $venvPy + '（生成 Word 标书前需安装）')
}

Write-Host ''
Write-Host '[4] 公告直采运行环境' -ForegroundColor Cyan
$node = Get-Command node -ErrorAction SilentlyContinue
if ($node) { P $true ('Node.js 已安装：' + (& $node.Source --version 2>$null) + '（采集脚本需要）') }
else { P $false 'Node.js 未安装：采集脚本无法运行，请到 nodejs.org 安装 LTS 版' }

Write-Host ''
Write-Host '[5] 浏览器工具（可选）' -ForegroundColor Cyan
$bsk = Get-Command bsk -ErrorAction SilentlyContinue
if ($bsk) { P $true ('bsk 已安装：' + $bsk.Source) } else { S 'bsk 未安装（仅登录平台下载附件时需要）' }

Write-Host ''
Write-Host '==================================================' -ForegroundColor White
Write-Host ('  自检结果：通过 ' + $script:pass + ' 项，失败 ' + $script:fail + ' 项') -ForegroundColor $(if ($script:fail -eq 0) { 'Green' } else { 'Yellow' })
Write-Host '==================================================' -ForegroundColor White
if ($script:fail -eq 0) {
  Write-Host '  可以开始使用：重启 WorkBuddy 后说"帮我找项目"。' -ForegroundColor Green
} else {
  Write-Host '  存在失败项，请按上面的提示处理，或重新运行一键安装。' -ForegroundColor Yellow
}
Write-Host ''
