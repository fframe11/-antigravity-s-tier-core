---
name: auto-swarm-workflow
description: Machine-global Auto-Swarm Agent Workflow (3-Tier Auto Triage, 2-Pool Auto-Effort Swarm for >=9/11 files or >=2 streams, Rolling 15 Checkpoints, Pre-Action Backup + SHA-256 Rollback, /approve gate, /handoff vs /compact, /no-code, /no-detail). Works directly in any project via ~/.gemini/scripts/global_workflow_ops.py without requiring project-local .agents/.
---

# Global Auto-Swarm Agent Workflow

> **Runtime Mode:** Works globally on any workspace via `~/.gemini/scripts/global_workflow_ops.py` (or project `.agents/scripts/workflow_ops.py` if present).

## 1. Interaction Modes (`/no-code`, `/no-detail`, `/more-detail`)
- **Default Q&A / Status (`/no-code` / `/no-detail`)**: Respond concisely in `3-5` plain-language bullets covering principles, decision conditions, and behavior; omit raw code blocks and untouched file lists.
- **Detailed Mode**: Expand automatically when planning (pre-`/approve`), editing code (report What happened, What changed, Next steps + file links), or when `/more-detail` is requested.

## 2. 3-Tier Auto Triage & 2-Pool Auto-Swarm
- **Tier 0 (In-line)**: `1-2` line fixes, `<= 3` file reads, or short Q&A.
- **Tier 1 (`invoke_subagent`)**: Scoped tasks (`1-8` files) or focused read/test delegation (`research` / `self`).
- **Tier 2 (`swarm` / `run_workflow`)**: Trigger automatically when modifying **`>= 9` files** (excluding artifacts/checkpoints) OR splitting into **`>= 2` clearly disjoint workstreams**:
  - **2-Pool Auto-Effort Matrix**: Prefer **`Claude and GPT Models`** (`claude-opus-5-5-high` lead, `claude-sonnet-5-5-medium/high` builder, `gpt-oss-120b-medium` verifier/researcher) until primary pool hits `0%`, then fall back to **`Gemini Models`** (`gemini-pro-orchestrator-neon`, `gemini-4-neon-*`, `gemini-4-hydrogen-*`). Halt Auto-Swarm if fallback pool `< 20%`.
  - **Dirty-Tree Safety**: On repositories with uncommitted local changes, always use `workspace:"inherit"` with strictly disjoint file ownership (never `workspace:"share"`, which omits uncommitted edits).

## 3. Supreme `/approve` Gate & Pre-Action Backup
1. Summarize atomic steps, target files, and Acceptance Criteria; check conflicts/redundancies; compare Pros/Cons on divergent options.
2. Present a clickable `ask_question` approval menu (`Approve` / `Cancel`) and await explicit approval before editing production code (skip only for trivial 1-2 line explicit fixes or post-approval in-scope bug fixes).
3. Before modifying critical or multi-file targets, run Pre-Action Backup:
   ```bash
   python ~/.gemini/scripts/global_workflow_ops.py --project-dir "." backup --topic "<topic>" <files...>
   ```
   *(If `.agents/scripts/workflow_ops.py` exists in the project, use that instead.)*

## 4. Rolling 15 Checkpoints, `> 300` Line Rule & `/handoff` vs `/compact`
- **File Read Budget**: Never read files `> 300` lines whole; search with `rg`/`grep` first and read targeted line ranges (`StartLine`/`EndLine`).
- **Rolling 15 Checkpoints**: Persist turn summaries and $O(1)$ state via:
  ```bash
  python ~/.gemini/scripts/global_workflow_ops.py --project-dir "." log-turn --title "<title>" --summary "<summary>"
  ```
- **Context Quota Warning (`10-12` turns / `~35` calls / `<CONTEXT_SUMMARY>`)**: Offer a clickable `ask_question` menu between:
  1. **`/handoff` (Recommended)** — run `global_workflow_ops.py --project-dir "." handoff --objective "<next>"` to generate `HANDOFF.md` + ready-to-paste starter prompt for a new chat window.
  2. **Native `/compact`** — instruct the user to type `/compact` and press `Enter` to compact the current window.
  3. **Continue as-is**.
- **Recovery & Diff**:
  ```bash
  python ~/.gemini/scripts/global_workflow_ops.py --project-dir "." diff
  python ~/.gemini/scripts/global_workflow_ops.py --project-dir "." rollback --backup "<dir>" [--apply]
  ```
