# Antigravity Execution & Verification Contract (`AGENTS.md`)

> **Scope:** Operational checklist paired with `~/.gemini/GEMINI.md`. Kept `<= 12,000` bytes (under Antigravity's `24,000`-byte cap) with zero duplication.

## 1. Pre-Flight & Execution Sequence
For every non-trivial engineering task (`MEDIUM` / `HIGH`), execute in order:
1. **Before Planning:** Classify tier (`LOW` / `MEDIUM` / `HIGH`) and select `<= 3-5` matching skills from `GEMINI.md` §3 (`planning-and-task-breakdown`, `spec-driven-development`; add `stitch` + `frontend-ui-engineering` if UI; `user-persona` if reporting).
2. **Pre-Action Safety:** Run `python ~/.gemini/scripts/global_workflow_ops.py --project-dir "." backup --topic "<slug>" <files...>` (or project `.agents/scripts/workflow_ops.py`) before risky/multi-file edits.
3. **Implementation:** Apply minimal diffs (`code-simplification`), enforce Zod input validation, parameterized DB queries, BOLA/BFLA checks, and atomic transactions (`SELECT ... FOR UPDATE` / `Idempotency-Key` for inventory/payment).
4. **Before Claiming Done (Empirical Evidence Gate):**
   - Run real tests/build (`npm test`, `pytest`, `npm run build`) and security scans (active Semgrep/Bandit MCP or local CLI).
   - Inspect `git diff` (or `global_workflow_ops.py diff`) and run relevant guardrail linters (`audit-ai-slop.ps1`, `audit-architecture-boundaries.ps1`, `audit-mermaid-parity.ps1` with `-TargetDir "."`).
   - Only report checks as passing if executed after the final edit with observed exit codes and output.

## 2. Priority Routing & Risk Gates
- **Priority Order:** Critical Requirements -> Security -> Correctness -> Architecture -> Performance -> UX.
- **Conflict Resolution:** When active skills conflict (e.g., latency vs. complexity), state the trade-off explicitly, resolve per project constraints, and record an ADR (`documentation-and-adrs`).
- **MCP / Command Risk Gates:**
  - *Read / Analyze* (`git diff`, log checks, read-only scans): Execute automatically.
  - *Write / Modify* (code edits, PR creation, Notion updates): Require verified targets and `/approve` for non-trivial plans.
  - *Delete / Deploy / Push `main`* (container eviction, destructive SQL, PR merge, `git push main`): **STOP and require explicit human approval** (`ยืนยันไม่ได้เผลอ` for `main`/`master`).

## 3. Post-Execution Verification Loop & Circuit Breaker
1. Save changes -> 2. Run automated tests -> 3. Security scan -> 4. Diff review -> 5. Runtime smoke / browser screenshot (`1440px` + `375px` for UI).
- **Retry Cap:** Maximum **3** repair attempts on the same root cause. On failure `#2`, question the premise; on failure `#3`, halt and report root cause + evidence to the user.
