<#
.SYNOPSIS
    Antigravity S-Tier Configuration Installer (Windows PowerShell)
.DESCRIPTION
    Automates the installation of all Antigravity S-Tier skills (98+),
    global rules (GEMINI.md, AGENTS.md), project guardrails, plugins,
    and MCP servers into ~/.gemini.
#>

param (
    [switch]$Force = $false,
    [switch]$SkipMcp = $false,
    [switch]$MergeMcp = $false
)

$ErrorActionPreference = "Stop"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  ANTIGRAVITY S-TIER ENTERPRISE SETUP INSTALLER (Windows) " -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

$userHome = [System.Environment]::GetFolderPath([System.Environment+SpecialFolder]::UserProfile)
$geminiDir = Join-Path $userHome ".gemini"
$configDir = Join-Path $geminiDir "config"
$skillsDir = Join-Path $configDir "skills"
$templatesDir = Join-Path $geminiDir "templates"
$pluginsDir = Join-Path $configDir "plugins"
$mcpDir = Join-Path $geminiDir "mcp-servers"
$scriptsDir = Join-Path $geminiDir "scripts"
$docsDir = Join-Path $geminiDir "docs"

$repoRoot = $PSScriptRoot

Write-Host "`n[1/6] Target Environment:" -ForegroundColor Yellow
Write-Host "  User Profile : $userHome"
Write-Host "  Gemini Home  : $geminiDir"

# Create directories
New-Item -ItemType Directory -Path $geminiDir -Force | Out-Null
New-Item -ItemType Directory -Path $configDir -Force | Out-Null
New-Item -ItemType Directory -Path $skillsDir -Force | Out-Null
New-Item -ItemType Directory -Path $templatesDir -Force | Out-Null
New-Item -ItemType Directory -Path $pluginsDir -Force | Out-Null
New-Item -ItemType Directory -Path $mcpDir -Force | Out-Null
New-Item -ItemType Directory -Path $scriptsDir -Force | Out-Null
New-Item -ItemType Directory -Path $docsDir -Force | Out-Null

# 1. Install Skills
Write-Host "`n[2/6] Installing 161+ S-Tier Skills..." -ForegroundColor Yellow
$srcSkills = Join-Path $repoRoot "skills"
if (Test-Path $srcSkills) {
    Copy-Item -Path "$srcSkills\*" -Destination $skillsDir -Recurse -Force
    $count = (Get-ChildItem $skillsDir -Directory).Count
    Write-Host "  -> Successfully installed $count skills in $skillsDir" -ForegroundColor Green
}

# 2. Install Guardrails & Templates
Write-Host "`n[3/6] Installing Project Guardrails & Templates..." -ForegroundColor Yellow
$srcTemplates = Join-Path $repoRoot "templates"
if (Test-Path $srcTemplates) {
    Copy-Item -Path "$srcTemplates\*" -Destination $templatesDir -Recurse -Force
    Write-Host "  -> Guardrails & templates synced to $templatesDir" -ForegroundColor Green
}

# 3. Install Global Rules (GEMINI.md & AGENTS.md)
Write-Host "`n[4/6] Installing Global Cognitive Rules & Invariants..." -ForegroundColor Yellow
$srcRules = Join-Path $repoRoot "rules"
if (Test-Path $srcRules) {
    # Resolve '~' paths to active $userHome for native machine path compatibility (UTF-8 without BOM)
    $utf8NoBom = [System.Text.UTF8Encoding]::new($false)
    $rawGemini = Get-Content -Path "$srcRules\GEMINI.md" -Raw -Encoding UTF8
    $adaptedGemini = $rawGemini.Replace('~/.gemini', "$userHome\.gemini").Replace('~\\.gemini', "$userHome\.gemini").Replace('~/security_repos', "$userHome\security_repos").Replace('C:\Users\ffram', $userHome)
    [System.IO.File]::WriteAllText("$geminiDir\GEMINI.md", $adaptedGemini, $utf8NoBom)

    $rawAgents = Get-Content -Path "$srcRules\AGENTS.md" -Raw -Encoding UTF8
    $adaptedAgents = $rawAgents.Replace('~/.gemini', "$userHome\.gemini").Replace('~\\.gemini', "$userHome\.gemini").Replace('~/security_repos', "$userHome\security_repos").Replace('C:\Users\ffram', $userHome)
    [System.IO.File]::WriteAllText("$geminiDir\AGENTS.md", $adaptedAgents, $utf8NoBom)
    Write-Host "  -> Copied GEMINI.md and AGENTS.md to $geminiDir (with user path auto-adapted)" -ForegroundColor Green
}

# 3b. Install Machine-Global Scripts & On-Demand Reference Docs
$srcScripts = Join-Path $repoRoot "scripts"
if (Test-Path $srcScripts) {
    Copy-Item -Path "$srcScripts\*" -Destination $scriptsDir -Recurse -Force
    Write-Host "  -> Machine-global scripts synced to $scriptsDir" -ForegroundColor Green
}
$srcDocs = Join-Path $repoRoot "docs"
if (Test-Path $srcDocs) {
    Copy-Item -Path "$srcDocs\*" -Destination $docsDir -Recurse -Force
    Write-Host "  -> On-demand reference docs synced to $docsDir" -ForegroundColor Green
}

# 4. Install Plugins
Write-Host "`n[5/6] Installing Plugins..." -ForegroundColor Yellow
$srcPlugins = Join-Path $repoRoot "plugins"
if (Test-Path $srcPlugins) {
    Copy-Item -Path "$srcPlugins\*" -Destination $pluginsDir -Recurse -Force
    Write-Host "  -> Plugins synced to $pluginsDir" -ForegroundColor Green
}

# 5. Setup Custom MCP Servers & MCP Config
Write-Host "`n[6/6] Configuring MCP Servers..." -ForegroundColor Yellow
if (-not $SkipMcp) {
    $srcMcpServers = Join-Path $repoRoot "mcp\custom-servers"
    if (Test-Path $srcMcpServers) {
        Copy-Item -Path "$srcMcpServers\*" -Destination $mcpDir -Recurse -Force
        Write-Host "  -> Custom MCP servers copied to $mcpDir" -ForegroundColor Green
    }

    # Ensure FastMCP dependency is installed for custom Python servers (Godkiller, Bandit, etc.)
    if (Get-Command python -ErrorAction SilentlyContinue) {
        python -c "import mcp" 2>$null
        if ($LASTEXITCODE -ne 0) {
            Write-Host "  -> Installing Python 'mcp' dependency for custom MCP servers..." -ForegroundColor Cyan
            pip install mcp --quiet
        }
    }

    $templateFile = Join-Path $repoRoot "mcp\mcp_config.template.json"
    $targetMcpConfig = Join-Path $configDir "mcp_config.json"

    if (Test-Path $templateFile) {
        # Backup existing
        if ((Test-Path $targetMcpConfig) -and (-not $Force -or $MergeMcp)) {
            Copy-Item -Path $targetMcpConfig -Destination "$targetMcpConfig.bak" -Force
            Write-Host "  -> Backed up existing mcp_config.json to .bak" -ForegroundColor Cyan
        }

        # Replace {{USER_HOME}} with actual $userHome
        $escapedHome = $userHome.Replace('\', '\\')
        $rawTemplate = Get-Content -Path $templateFile -Raw -Encoding UTF8
        $finalConfig = $rawTemplate.Replace('{{USER_HOME}}', $escapedHome)

        # Update specific custom-servers path to point to $mcpDir
        $escapedMcpDir = $mcpDir.Replace('\', '\\')
        $finalConfig = $finalConfig.Replace("{{USER_HOME}}\\security_repos", $escapedMcpDir)

        $utf8NoBom = [System.Text.UTF8Encoding]::new($false)
        if ($MergeMcp -and (Test-Path $targetMcpConfig)) {
            $existingJson = Get-Content -Path $targetMcpConfig -Raw -Encoding UTF8 | ConvertFrom-Json
            $templateJson = $finalConfig | ConvertFrom-Json
            if (-not $existingJson.mcpServers) {
                $existingJson | Add-Member -MemberType NoteProperty -Name "mcpServers" -Value ([PSCustomObject]@{})
            }
            foreach ($prop in $templateJson.mcpServers.PSObject.Properties) {
                if (-not ($existingJson.mcpServers.PSObject.Properties.Name -contains $prop.Name)) {
                    $existingJson.mcpServers | Add-Member -MemberType NoteProperty -Name $prop.Name -Value $prop.Value
                }
            }
            [System.IO.File]::WriteAllText($targetMcpConfig, ($existingJson | ConvertTo-Json -Depth 10), $utf8NoBom)
            Write-Host "  -> Merged template MCP servers into existing $targetMcpConfig (existing keys preserved)" -ForegroundColor Green
        } else {
            [System.IO.File]::WriteAllText($targetMcpConfig, $finalConfig, $utf8NoBom)
            Write-Host "  -> Successfully generated active $targetMcpConfig" -ForegroundColor Green
        }
    }
}

# 6. Install Lessons & Postmortems DB
Write-Host "`n[7/8] Installing Epistemic Lessons & Incident Postmortems..." -ForegroundColor Yellow
$godkillerDir = Join-Path $geminiDir "godkiller_data"
New-Item -ItemType Directory -Path $godkillerDir -Force | Out-Null
$srcLessonsDb = Join-Path $repoRoot "lessons\lessons.db"
if (Test-Path $srcLessonsDb) {
    Copy-Item -Path $srcLessonsDb -Destination "$godkillerDir\lessons.db" -Force
    Write-Host "  -> Epistemic lessons database synced to $godkillerDir\lessons.db" -ForegroundColor Green
}
$srcUiArt = Join-Path $repoRoot "lessons\ui_artifacts"
if (Test-Path $srcUiArt) {
    $dstUiArt = Join-Path $godkillerDir "arena\results\ui_artifacts"
    New-Item -ItemType Directory -Path $dstUiArt -Force | Out-Null
    Copy-Item -Path "$srcUiArt\*" -Destination $dstUiArt -Force
    Write-Host "  -> Synced 21 QA journey verification manifests to $dstUiArt" -ForegroundColor Green
}

# 7. Install Antigravity System Internals (MCP Schemas, Builtin Skills, Bin, Prompting)
Write-Host "`n[8/8] Installing Antigravity System Internals (MCP Tool Schemas, Builtins, Tools)..." -ForegroundColor Yellow
$agSystemDir = Join-Path $geminiDir "antigravity"
New-Item -ItemType Directory -Path $agSystemDir -Force | Out-Null
$srcAgSystem = Join-Path $repoRoot "antigravity-system"
if (Test-Path $srcAgSystem) {
    Copy-Item -Path "$srcAgSystem\*" -Destination $agSystemDir -Recurse -Force
    Write-Host "  -> Antigravity MCP tool schemas (46 tool suites) & builtin skills deployed to $agSystemDir" -ForegroundColor Green
}

Write-Host "`n==========================================================" -ForegroundColor Green
Write-Host "  INSTALLATION COMPLETE! ANTIGRAVITY IS NOW S-TIER READY   " -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green
Write-Host "What's now active:" -ForegroundColor Cyan
Write-Host "  [+] 161+ Production Skills (Frontend 5-Source, Stitch, OWASP, SecuritySkills, Semgrep, REA, x64dbg, Mobile, Stealth-Browser, Auto-Swarm, etc.)"
Write-Host "  [+] 15 Native Antigravity Built-in Skills (agy-customizations, native_swarm, run-workflow, generative_ui, etc.)"
Write-Host "  [+] 46 MCP Tool Schema Suites (Godkiller, Stitch, Notion, Playwright, Semgrep, etc.)"
Write-Host "  [+] Machine-Global Workflow Scripts (~/.gemini/scripts/global_workflow_ops.py) + On-Demand Docs (~/.gemini/docs/references/)"
Write-Host "  [+] Auto-Swarm Agent Workflow Template (templates/agent-workflow-auto-swarm + init-auto-swarm-workflow.ps1)"
Write-Host "  [+] 4-Layer Git Push Safety Policy (git-push-policy.md)"
Write-Host "  [+] User Persona (Senior Dev Voice, Cognitive Thinking Reference & Archive)"
Write-Host "  [+] API Incident Lessons (lessons.db, sprint-1-auth-api-fix, BOLA/BFLA guards)"
Write-Host "  [+] 21 UI Journey Verification Manifests (godkiller_data/arena/results/ui_artifacts)"
Write-Host "  [+] Enterprise Guardrails (Mermaid Parity, AI-Slop Audits, Boundary Checks)"
Write-Host "  [+] Global Persona & Anti-AI Template Rules (GEMINI.md / AGENTS.md)"
Write-Host "  [+] Complete MCP Server Mesh (Godkiller, Notion, Semgrep, Playwright, etc.)"
Write-Host "`nTo verify, start Antigravity and ask: 'ตอนนี้ skill และ mcp ที่มีทั้งหมดมีอะไรบ้าง'`n"
