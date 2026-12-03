# ==============================================================================
# Antigravity Auto-Swarm Agent Workflow Initializer (Windows PowerShell)
# Source: https://github.com/strongerea-ops/Antigravity-Agent-Workflow-with-Auto-Swarm
# Installs AGENTS.md, .agents/, artifacts/, MANUAL_EN.md, MANUAL_TH.md into a project
# ==============================================================================
param (
    [string]$TargetDir = (Get-Location).Path,
    [string]$Lang = "",
    [switch]$Force = $false
)

$ErrorActionPreference = "Stop"
$userHome = [System.Environment]::GetFolderPath([System.Environment+SpecialFolder]::UserProfile)
$TemplateDir = Join-Path $userHome ".gemini\templates\agent-workflow-auto-swarm"
if (-not (Test-Path $TemplateDir)) {
    $TemplateDir = Join-Path $PSScriptRoot "agent-workflow-auto-swarm"
}

if (-not (Test-Path $TemplateDir)) {
    throw "Auto-Swarm Workflow template directory not found at $TemplateDir"
}

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  Initializing Auto-Swarm Agent Workflow in: $TargetDir" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

if (-not (Test-Path $TargetDir)) {
    New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
}

# Core workflow files and directories (avoid overwriting an existing project's README.md)
$itemsToCopy = @("AGENTS.md", "MANUAL_EN.md", "MANUAL_TH.md", ".agents", "artifacts")

foreach ($item in $itemsToCopy) {
    $srcPath = Join-Path $TemplateDir $item
    $dstPath = Join-Path $TargetDir $item
    if (-not (Test-Path $srcPath)) { continue }

    if ((Test-Path $dstPath) -and (-not $Force)) {
        Write-Host "[!] Skipped existing '$item' (pass -Force to overwrite)" -ForegroundColor Yellow
        continue
    }

    Copy-Item -Path $srcPath -Destination $dstPath -Recurse -Force
    Write-Host "[+] Installed $item" -ForegroundColor Green
}

Write-Host "[+] Note: See MANUAL_TH.md and MANUAL_EN.md for full workflow documentation." -ForegroundColor Cyan

# Merge workflow entries into .gitignore safely without overwriting user rules
$gitIgnoreDst = Join-Path $TargetDir ".gitignore"
$workflowIgnores = @("backup/", ".agents/ck/last_alert.log", "__pycache__/", "*.pyc")
if (-not (Test-Path $gitIgnoreDst)) {
    Copy-Item -Path (Join-Path $TemplateDir ".gitignore") -Destination $gitIgnoreDst -Force
    Write-Host "[+] Created .gitignore with Auto-Swarm exclusions" -ForegroundColor Green
} else {
    $existingIgnore = Get-Content -Path $gitIgnoreDst -Raw -Encoding UTF8
    $missing = $workflowIgnores | Where-Object { $existingIgnore -notmatch [regex]::Escape($_) }
    if ($missing.Count -gt 0) {
        $appendBlock = "`n# Auto-Swarm Agent Workflow`n" + ($missing -join "`n") + "`n"
        Add-Content -Path $gitIgnoreDst -Value $appendBlock -Encoding UTF8
        Write-Host "[+] Appended Auto-Swarm exclusions to .gitignore" -ForegroundColor Green
    }
}

# Optional language setup & verification
Push-Location $TargetDir
try {
    if ($Lang -and (Test-Path ".agents\scripts\workflow_ops.py")) {
        python .agents/scripts/workflow_ops.py set-language --lang "$Lang"
    }
    if (Test-Path ".agents\scripts\verify_workflow.py") {
        python .agents/scripts/verify_workflow.py
    }
} finally {
    Pop-Location
}

Write-Host "==========================================================" -ForegroundColor Green
Write-Host "  Auto-Swarm Agent Workflow Ready!" -ForegroundColor Green
Write-Host "  Next: run 'python .agents/scripts/workflow_ops.py check-placeholders'" -ForegroundColor Cyan
Write-Host "  Docs: MANUAL_TH.md / MANUAL_EN.md" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Green
