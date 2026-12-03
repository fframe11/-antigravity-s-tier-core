# Antigravity S-Tier: Enterprise AI Agent Ecosystem

> **The Definitive Configuration, 162+ Skills Registry, 53 MCP Tool Schema Suites, Auto-Swarm Agent Workflow, and Guardrail Engine for Google Antigravity.**  
> Transform standard Antigravity into an elite Principal DevSecOps & Enterprise Full-Stack AI Engineer.

---

## 🚀 One-Prompt Auto-Installer (สำหรับสั่ง Antigravity บนเครื่องปลายทาง)

หากต้องการนำการตั้งค่าทั้งหมดนี้ไปติดตั้งบนเครื่องใหม่ หรือเครื่องอื่น ให้เปิด Antigravity บนเครื่องนั้น แล้ว **คัดลอก Prompt ด้านล่างนี้ส่งให้ Antigravity จัดการทันที**:

```text
โคลน repository https://github.com/fframe11/-antigravity-s-tier-core.git มาไว้ที่เครื่อง
จากนั้นให้สำรวจหา User Home Directory ของเครื่องนี้โดยอัตโนมัติ (Dynamic Path Resolution เช่น $env:USERPROFILE บน Windows หรือ $HOME บน macOS/Linux) แล้วรันสคริปต์ติดตั้งเพื่อทับการตั้งค่าเดิม (~/.gemini) ให้กลายเป็นระบบระดับ Enterprise S-Tier:

1. ตรวจสอบระบบปฏิบัติการและรันตัวติดตั้ง:
   - หากเป็น Windows (PowerShell) ให้รัน:
     powershell -ExecutionPolicy Bypass -File .\antigravity-s-tier-core\install.ps1 -Force
   - หากเป็น macOS / Linux (Bash) ให้รัน:
     chmod +x ./antigravity-s-tier-core/install.sh && ./antigravity-s-tier-core/install.sh

2. ปรับแต่ง Path ให้ตรงกับเครื่องปัจจุบันโดยอัตโนมัติ (Zero Hardcoded Paths):
   - สคริปต์จะแปลง Path ทั้งหมดใน GEMINI.md, AGENTS.md, และ mcp_config.json ให้แมปตรงกับ User Profile ของเครื่องนี้อัตโนมัติ ห้ามมี path ชี้ไปที่เครื่องเดิมหรือ username อื่น
   - ติดตั้ง 162+ S-Tier Skills (Frontend 5-Source, Stitch, Human Dashboard, OWASP, Security Hardening, REA, x64dbg, Mobile, Stealth-Browser, etc.) ลงใน ~/.gemini/config/skills/
   - ติดตั้ง 53 MCP Tool Schema Suites และ 14+ Built-in Skills (รวม native_swarm, run-workflow) ลงใน ~/.gemini/antigravity/
   - ติดตั้ง Auto-Swarm Agent Workflow Template (จาก strongerea-ops/Antigravity-Agent-Workflow-with-Auto-Swarm) ลงใน ~/.gemini/templates/agent-workflow-auto-swarm/ พร้อมสคริปต์ init-auto-swarm-workflow.ps1 / .sh
   - ติดตั้ง User Persona (เสียงวิศวกรอาวุโสสมจริง), กฎ Universal Bot Template Ban, และ 4-Layer Git Push Policy
   - ซิงค์บทเรียนข้อผิดพลาดระบบ (lessons.db / 21 UI journey manifests) เข้าสู่ godkiller_data

3. เมื่อติดตั้งเสร็จ ให้รันตรวจสอบสถานะ:
   - สแกนดูว่า ~/.gemini/config/skills/ มีครบ 162 skills หรือไม่
   - ตรวจสอบว่าไฟล์ GEMINI.md และ mcp_config.json แมป path ถูกต้องตรงกับเครื่องนี้

4. รายงานส่งมอบพร้อมคู่มือตั้งค่า API Keys ส่วนตัวแบบจับมือทำ (Hand-holding Guide):
   - ตอบกลับผู้ใช้ทันทีหลังติดตั้งเสร็จ โดยแจ้งให้ชัดเจนว่าระบบไม่ได้แนบ API Key ส่วนตัวใดๆ ของผู้สร้าง (ffram) มาด้วย เพื่อความปลอดภัยสูงสุดตามหลัก DevSecOps (Zero Credential Leakage)
   - แนะนำวิธีใส่ Key ทีละบริการแบบจับมือทำ:
     * GitHub MCP: ต้องใช้ Personal Access Token (classic) มีสิทธิ์ repo, workflow, read:org สร้างได้ที่ https://github.com/settings/tokens
     * Unsplash MCP (Optional): ต้องใช้ Access Key สมัครฟรีที่ https://unsplash.com/developers (หากไม่ใส่จะใช้ภาพคัดสรร CDN ในตัว)
     * Google Image Search MCP (Optional): ต้องใช้ API Key และ CX Search Engine ID จาก https://console.cloud.google.com/ และ https://programmablesearchengine.google.com/
     * Notion & Canva MCP: ไม่ต้องใส่ Key เอง ระบบจะเด้งหน้า OAuth ให้กด Login บนเบราว์เซอร์อัตโนมัติเมื่อเรียกใช้
   - ชี้เป้า Path ไฟล์จริงของเครื่องนี้ที่ต้องเปิดเข้าไปใส่ Key (เช่น Windows: %USERPROFILE%\.gemini\config\mcp_config.json หรือ macOS/Linux: ~/.gemini/config/mcp_config.json) พร้อมแสดงตัวอย่างโค้ด JSON ที่ต้องวางอย่างชัดเจน
```

---

## 🔑 การตั้งค่า API Keys ส่วนตัว (Hand-Holding Setup Guide)

> **Zero-Exposure Security Policy**: เพื่อความปลอดภัยสูงสุดระดับ DevSecOps ระบบนี้ **ไม่ได้บันทึกหรือแนบ API Key หรือ GitHub PAT ส่วนตัวของผู้สร้าง (`ffram`) มาด้วย**  
> ผู้ใช้งานจะต้องนำ Key บัญชีของตนเองมาใส่ตามขั้นตอนด้านล่างนี้:

### 📍 ตำแหน่งไฟล์สำหรับใส่ Key (Configuration Path):
- **Windows**: `%USERPROFILE%\.gemini\config\mcp_config.json` (หรือ `C:\Users\<ชื่อผู้ใช้>\.gemini\config\mcp_config.json`)
- **macOS / Linux**: `~/.gemini/config/mcp_config.json`

### 🛠️ บริการที่ต้องใส่ Key และวิธีขอทีละสเต็ป:

1. **GitHub MCP (`github`)** — *สำหรับฟังก์ชันสร้าง PR, Branch, ตรวจสอบ CI และค้นหาโค้ด*
   - **วิธีขอ**: ไปที่ [GitHub Token Settings](https://github.com/settings/tokens) -> กด **"Generate new token (classic)"** -> ตั้งชื่อ เช่น `Antigravity-Token` -> ติ๊กเลือก `repo`, `workflow`, `read:org` -> กด **Generate token** แล้วคัดลอกรหัส `ghp_...`
   - **จุดที่ใส่**: วางลงในฟิลด์ `"GITHUB_PERSONAL_ACCESS_TOKEN": "ghp_..."`

2. **Unsplash MCP (`unsplash`)** — *ทางเลือก สำหรับค้นหาภาพถ่ายความละเอียดสูงระดับโปรดักชัน*
   - **วิธีขอ**: ไปที่ [Unsplash Developers](https://unsplash.com/developers) -> สมัครบัญชีฟรี -> กด New Application -> คัดลอก **"Access Key"**
   - **จุดที่ใส่**: วางลงในฟิลด์ `"UNSPLASH_ACCESS_KEY": "..."`  
   *(หมายเหตุ: หากไม่ใส่ ระบบจะสลับไปใช้คลังภาพ CDN คัดสรรระดับโปรดักชันที่มีมาให้ในตัวโดยอัตโนมัติ)*

3. **Google Image Search MCP (`google-image-search`)** — *ทางเลือก สำหรับค้นหาภาพไดอะแกรมและโลโก้*
   - **วิธีขอ**: ขอ API Key ที่ [Google Cloud Console](https://console.cloud.google.com/apis/credentials) (เปิดใช้งาน Custom Search API) และสร้าง Search Engine เพื่อเอา CX ที่ [Programmable Search Engine](https://programmablesearchengine.google.com/)
   - **จุดที่ใส่**: วางใน `"GOOGLE_SEARCH_API_KEY": "..."` และ `"GOOGLE_SEARCH_CX": "..."`

4. **Notion MCP (`notion`) & Canva MCP (`canva`)** — *Zero Key (ล็อกอินผ่านเบราว์เซอร์อัตโนมัติ)*
   - ทั้งสองบริการใช้มาตรฐาน **OAuth Browser Authentication** ไม่ต้องกรอก Key ใดๆ ในไฟล์ Config เมื่อ Agent เรียกใช้ฟังก์ชันครั้งแรก ระบบจะเปิดหน้าต่างเบราว์เซอร์ให้กด Login อนุมัติสิทธิ์ในคลิกเดียว

*(อ่านคู่มือการตั้งค่าฉบับเต็มพร้อมตัวอย่าง JSON ได้ที่ [`docs/API_KEYS_SETUP_GUIDE.md`](docs/API_KEYS_SETUP_GUIDE.md))*

---

## ⚡ Quick Start (Manual 1-Click Installation)

Clone this repository and run the automated installer for your operating system:

### Windows (PowerShell)
```powershell
git clone https://github.com/fframe11/-antigravity-s-tier-core.git
cd antigravity-s-tier-core
.\install.ps1 -Force
```

### macOS / Linux (Bash)
```bash
git clone https://github.com/fframe11/-antigravity-s-tier-core.git
cd antigravity-s-tier-core
chmod +x install.sh
./install.sh
```

The installer automatically:
1. Deploys **162+ S-Tier Skills** into `~/.gemini/config/skills/` (including 50+ Cybersecurity Skills, Semgrep AST Rules, OWASP Top 10, REA, x64dbg, Mobile, Stealth-Browser)
2. Deploys **14+ Native Antigravity Built-in Skills** (`native_swarm`, `run-workflow`, `agy-customizations`, etc.) and **53 MCP Tool Schema Suites** into `~/.gemini/antigravity/`
3. Configures **Enterprise Project Guardrails**, **4-Layer Git Push Policy**, and the **Auto-Swarm Agent Workflow Template** (`strongerea-ops/Antigravity-Agent-Workflow-with-Auto-Swarm`) in `~/.gemini/templates/`
4. Installs global cognitive rules (`GEMINI.md`, `AGENTS.md`) and User Persona into `~/.gemini/`
5. Deploys custom MCP servers (`code-analysis`, `vulnerability-scanner`, `unsplash`, `google-image-search`)
6. Deploys **Epistemic Lessons Database** (`lessons.db` & 21 UI journey verification manifests)
7. Generates the active `mcp_config.json` tailored to your local user home directory (supports `-MergeMcp` to preserve existing custom MCP servers or `-SkipMcp`)

---

## 🤖 Integrated Auto-Swarm Agent Workflow (`templates/agent-workflow-auto-swarm/`)

Bundled directly from [`strongerea-ops/Antigravity-Agent-Workflow-with-Auto-Swarm`](https://github.com/strongerea-ops/Antigravity-Agent-Workflow-with-Auto-Swarm) (GPL-3.0) as a pure-workflow, zero-dependency Python 3.10+ project template:
- **4-Role Agent Team**: `@lead` (Planner/Triage), `@builder` (Backup + Minimal Diff), `@verifier` (Read-Only QA), `@researcher` (Read-Only Explorer).
- **3-Tier Auto-Triage & 2-Pool Auto-Swarm**: Tier 0 inline -> Tier 1 `invoke_subagent` (`1–10` files) -> Tier 2 `swarm` (`>= 11` files or `>= 2` disjoint workstreams) with Auto-Effort (`Claude and GPT Models` to `0%` first -> `Gemini Models` fallback).
- **Rolling 15 Checkpoints & `/handoff` / `/compact` Guard**: Saves 15 rolling snapshots in `.agents/ck/` for $O(1)$ rehydration and prompts at 10–12 turns or `> 300` lines.
- **Pre-Action Backup, `/approve`, `/no-code` & `/no-detail`**: Blocks protected edits without backup (`.agents/hooks.json`), requires clickable `/approve` before edits, provides `SHA-256` verified `rollback` & 30-day `prune`, and defaults Q&A to concise `/no-code` / `/no-detail`.
- **1-Command Project Initialization**:
  ```powershell
  # Windows (PowerShell)
  powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.gemini\templates\init-auto-swarm-workflow.ps1" -TargetDir "." -Lang "Thai"
  ```
  ```bash
  # macOS / Linux (Bash)
  ~/.gemini/templates/init-auto-swarm-workflow.sh "." "English"
  ```
  *(Or pass `-WithAutoSwarm` to `init-guardrails.ps1`. Full manuals in `MANUAL_TH.md` and `MANUAL_EN.md`.)*

---

## 🏛️ Architecture & System Structure

```
antigravity-s-tier-core/
├── skills/                     # 162+ Production-Grade Agent Skills
│   ├── five-source-frontend/   # 5-Source UI sourcing invariant (21st.dev, aceternity, etc.)
│   ├── stitch/                 # Google Lab's @google/stitch design-first integration
│   ├── human-dashboard-design/ # Enterprise BI & Admin layouts (Next-Shadcn)
│   ├── anti-ui-slop/           # Zero-phantom UI & event handler verification
│   ├── security-and-hardening/ # Supply-chain, attack surface & auth hardening
│   ├── owasp-cheatsheets/      # OWASP Top 10 secure coding guidelines
│   ├── user-persona/           # Authentic senior engineering voice & decision engine
│   ├── code-security/          # Semgrep AST rules (30+ vulnerability scanners)
│   ├── llm-security/           # OWASP LLM Top 10 & prompt injection defenses
│   ├── 45+ SecuritySkills/     # Cloud, AppSec, IAM, Network, DevSecOps, Incident Response
│   └── ... (150+ more, incl. anatomy, REA, x64dbg-mcp, mobile-automation, stealth-browser-mcp)
├── rules/                      # Global Cognitive Invariants & Rules
│   ├── GEMINI.md               # S-Tier Master Rules (Godkiller orchestration, UI invariants)
│   ├── AGENTS.md               # Execution guidelines and invariant constraints
│   └── git-push-policy.md      # 4-layer Git Push safety and verification policy
├── docs/                       # Definitive Technical & Cognitive Manuals
│   ├── API_MISTAKES_AND_LESSONS.md # Fatal API mistakes, real postmortems & defense patterns
│   └── COGNITIVE_PERSONA_ARCHITECTURE.md # 3-layer cognitive thinking reference & preview
├── lessons/                    # Epistemic Postmortems Database
│   ├── lessons.db              # Godkiller memory SQLite database
│   ├── lessons.json            # Human-readable export of validated architectural lessons
│   └── ui_artifacts/           # 21 QA journey verification manifests
├── scripts/                    # Helper Tooling & Knowledge Base Synchronization
│   ├── clone_repos.py          # Parallel cloner for 24 architecture & security repos
│   └── clone_more_repos.py     # Cloner for 16 agent evaluation & cloud-native repos
├── templates/                  # Automated Project Guardrails & Auto-Swarm Workflow
│   ├── init-guardrails.ps1     # 1-click project onboarding guardrail injector (-WithAutoSwarm)
│   ├── init-auto-swarm-workflow.ps1 / .sh # 1-click Auto-Swarm Agent Workflow initializer
│   ├── agent-workflow-auto-swarm/ # Pure-workflow Auto-Swarm kit (strongerea-ops, GPL-3.0)
│   │   ├── AGENTS.md           # Project workflow rulebook (<= 24 KB)
│   │   ├── MANUAL_TH.md / MANUAL_EN.md # Complete Thai & English user manuals
│   │   ├── .agents/            # 4 agents, 4 skills, 4 rule files, hooks.json, Python scripts
│   │   └── artifacts/          # User-managed reference records (never auto-deleted)
│   └── project-guardrails/     # Injected into every new/existing workspace
│       ├── CLAUDE.md           # Project rules with non-negotiable invariants
│       ├── audit-ai-slop.ps1   # Scanner for AI writing & UI slop
│       ├── audit-mermaid-parity.ps1 # 100% diagram-to-code parity verifier
│       ├── audit-architecture-boundaries.ps1 # Dependency layer boundary checker
│       ├── backup-project.ps1  # Atomic workspace backup script
│       └── watch-autocommit.ps1# Continuous git background commit watcher
├── mcp/                        # Model Context Protocol (MCP) Mesh
│   ├── mcp_config.template.json# Portable multi-platform MCP configuration
│   └── custom-servers/         # Embedded Python MCP servers
│       ├── code-analysis-mcp/  # AST code analyzer & dependency mapper
│       ├── mcp-scanner/        # Semgrep & OWASP vulnerability scanner
│       ├── unsplash-mcp/       # Context-aware authentic photo discovery
│       └── google-image-search-mcp/ # Technical diagram & product reference search
├── plugins/                    # Custom plugins (pm-orchestrator, remotion)
├── antigravity-system/         # Native Antigravity Runtime Internals
│   ├── mcp/                    # 53 Tool suites schemas & instructions
│   ├── builtin/                # 14+ Native built-in skills (native_swarm, run-workflow, etc.)
│   ├── bin/                    # Agentapi CLI launcher & webm encoder
│   └── prompting/              # System prompt augmentations & browser specs
├── install.ps1                 # Windows PowerShell Installer (8-step automated setup)
├── install.sh                  # macOS/Linux POSIX Installer (8-step automated setup)
└── README.md                   # This documentation
```

---

## 🎯 Core Operating Invariants

### 1. Mandatory Stitch Design-First Invariant (`@google/stitch`)
- **Strict Rule:** The agent is **strictly forbidden** from writing React, Next.js, HTML, or CSS code for any new web page without first designing it via Google Lab's `@google/stitch` CLI (`stitch generate` / `stitch prototype`).
- **Workflow:** Design in Stitch -> Review with human -> Code in IDE -> Parity check via `stitch sync` and `stitch audit`.

### 2. The 5-Source Exclusive Frontend Sourcing Invariant
- To prevent generic AI templates, all frontend components, animations, and micro-interactions MUST be sourced strictly from 5 vetted platforms:
  1. `21st.dev`
  2. `ui.aceternity.com`
  3. `reactbits.dev`
  4. `uiverse.io`
  5. `godly.design`
- Directly integrated via `ui-registry-mcp` for instant search and retrieval.

### 3. The 8 Enterprise-Grade Production UI Components
1. **Dynamic Navbar & Hero Block:** Shadcn Navigation Menu with subtle glowing action CTA (`ring-1 ring-primary/20 shadow-sm`).
2. **Skeleton & Progressive Loading:** Container-bounded `<Skeleton />` wrappers (`animate-pulse bg-muted/60`) with fixed aspect ratios (0% CLS).
3. **High-Density Micro-Interactions:** Physics-based spring feedback (`whileHover={{ scale: 1.02 }}`, `focus-visible:ring-2`).
4. **Advanced Interactive Tables:** TanStack Table data grids with column toggles and pagination.
5. **Asymmetric Metric Dashboards:** 70/30 focal layouts inside unified containers (`border-foreground/10`) with tinted trend badges.
6. **Global Notification & Toasts:** Sonner modern toast notifications replacing naive `alert()`.
7. **Multi-Locale Domain Toggle:** Clean i18n Select dropdowns reading from dedicated JSON dictionaries (`locales/th.json`, `locales/en.json`).
8. **Defensive Footer Structure:** Multi-column sitemap matrix with muted text tones (`text-muted-foreground/80`).

### 4. Universal Ban on Bot Template Headers (Rule 5.0)
The model is strictly prohibited from outputting robotic time tags and template headings:
- ❌ BANNED: `**สถานะความคืบหน้าปัจจุบัน**`, `**Step X of Y**`, `**สิ่งที่ทำต่อได้ทันที (ใช้เวลา 1 นาที)**`, `**Next Action**`
- ✅ REQUIRED: Direct, peer-to-peer senior engineer communication. Lead with actionable code, shell commands, or clear progress descriptions immediately.

---

## 🛠️ MCP Server Mesh

| MCP Server | Type | Description |
|---|---|---|
| `godkiller-mcp` | Python | Epistemic task orchestration, multi-phase verification, blast radius gating |
| `canva` | Remote SSE | Canva design creation, brand kit sync, and visual asset exports |
| `ui-registry` | NPX | Sourcing components from Aceternity UI, 21st.dev, and 10+ registries |
| `vulnerability-scanner` | Python (Semgrep) | Local OWASP Top 10, AST security audits, and secrets detection |
| `code-analysis` | Python | Codebase AST parsing, circular dependency checks, and architecture mapping |
| `playwright` / `puppeteer` | NPX | End-to-end browser automation, visual regression screenshots, and form testing |
| `unsplash` | Python | High-resolution editorial photography sourcing (Anti-CLS) |
| `google-image-search` | Python | Technical diagram and brand visual references |
| `sqlite-mock` / `redis-cache-mock` | Python | Fast in-memory database and caching simulation |
| `notion` | Remote SSE | Knowledge base search, documentation sync, and task management |
| `docker-manager` | NPX | Docker container inspection, log analysis, and lifecycle control |
| `tradingview` | NPX | Market data analysis, crypto/stock/forex screening, and technical indicators |

---

## 🚀 Pushing to Your GitHub Repository

To push this repository to your own GitHub account:

```bash
cd c:\Users\ffram\Documents\antigravity\antigravity-s-tier-core

# 1. Create a new repository on GitHub named "antigravity-s-tier-core"
# 2. Add your remote
git remote add origin https://github.com/fframe11/-antigravity-s-tier-core.git

# 3. Rename branch to main (if not already)
git branch -M main

# 4. Push code
git push -u origin main
```

---

## 📜 License
MIT License. Free to use, customize, and distribute for personal and commercial agent workflows.
