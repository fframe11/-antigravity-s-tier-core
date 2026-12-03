# Production Guardrails & 28-Point Adversarial Review Matrix

> Read on demand for `MEDIUM` and `HIGH` engineering tasks.

## 1. The 28-Point Adversarial Review ("Break This Code" Red-Team Matrix)
Challenge every implementation against all applicable vectors before claiming done:
1. **Race Conditions / TOCTOU**: Concurrent requests overselling or double-spending (`SELECT ... FOR UPDATE`, Redis locks, 50-burst concurrency test).
2. **Authorization / BOLA**: Tenant A accessing Tenant B's object IDs or unguarded admin actions (BFLA).
3. **Input Validation Gap**: Missing Zod / DTO whitelist validation (`forbidNonWhitelisted`).
4. **State Machine Bypass**: Illegal direct transitions (e.g. `PENDING` -> `DELIVERED`).
5. **Partial DB Commit**: Multi-table writes outside an atomic transaction.
6. **Duplicate Replay**: Client double-submit without `Idempotency-Key` (`SET ... NX`).
7. **Timeout / Hang**: External API calls lacking bounded timeouts (e.g. 5s).
8. **Error Masking**: Empty `catch (e) {}` swallowing real failures.
9. **Sensitive Leakage**: Tokens, passwords, or PII in logs or error responses.
10. **Phantom UI / Orphan Elements**: Buttons/inputs/filters missing state or real handlers (`functional-ui-locking`).
11. **Raw Log Dump / Blind Chart Guessing**: Un-aggregated rows sent to charts or cardinality limits violated (`bi-chart-selection`).
12. **AI Slop UI / Monotonous Grid**: Static `p-4` everywhere, hard dark borders, missing hover/focus rings, >3 font scale tiers.
13. **Color/Shape Slop & Layout Thrashing**: Pure `#000000`, mismatched nested radii, missing `min-h-*` causing CLS flicker.
14. **Diagram-to-Code Parity Drift**: Schema/flow changed without updating Mermaid docs (`audit-mermaid-parity.ps1`).
15. **AI Slop Copywriting & Buzzwords**: Banned words (`delve`, `revolutionize`, `seamless`, `crucial`, `ปฏิวัติ`, `นวัตกรรมล้ำสมัย`, `อย่างราบรื่น`).
16. **Test Slop & Blind Route Leakage**: `/test-*`, `/debug-*`, `/sandbox` exposed in client navigation.
17. **Wordy Buttons / Paragraph Labels**: Button labels exceeding 1-3 concise action keywords.
18. **Binary Em-Dash Crutch**: Stylistic em-dashes (`—`) or en-dashes (`–`) in UI copy.
19. **No-Slop UI Restraints**: Floating rounded sidebars, heavy blur shadows (>8px), floating labels, gratuitous entrance animations.
20. **Hero Viewport Fit & Single-Intent CTA**: Hero overflowing initial viewport, subtext >20 words, duplicate CTA labels.
21. **Raw Unicode Emoji Slop**: Raw emojis (`📊`, `🛒`, `🛡️`) instead of tree-shaken SVG components (`lucide-react`).
22. **Vendor Maintenance & Circuit Breaker Collapse**: External vendor 5xx/timeout crashing UI instead of Circuit Breaker + maintenance banner + DLQ.
23. **Ghost Architecture / Cross-Layer Leak**: Client importing `@prisma/client`, `@/lib/db`, `@/server`, `fs` (`audit-architecture-boundaries.ps1`).
24. **Stale Cache / Missing Invalidation**: Mutations missing `queryClient.invalidateQueries`.
25. **Phantom Migration / Table Lock**: Adding `NOT NULL` without `DEFAULT` on active tables (must use 3-phase Expand-Contract).
26. **Main-Thread Media Ingestion / Heap OOM**: Missing magic-byte validation, >10MB upload, or synchronous resizing/AI inference on API main thread instead of worker queues.
27. **Client Environment Mismatch / Missing Manifest**: Missing `DEPLOYMENT.md`, `docker-compose.prod.yml`, or `.env.example` in clean delivery (`export-clean-delivery.ps1`).
28. **Localization Slop & Dual-Language Parentheses**: Hardcoded `คำไทย (English)` strings instead of `locales/th.json` + `locales/en.json` (`audit-ai-slop.ps1`).

## 2. Backend, Multi-Business & Operations Pillars
- **CI/CD & Killswitch**: Deploy via CI/CD (`.github/workflows/ci.yml`), wrap risky logic in `feature-flags`.
- **Fail-Fast Config & DB Guard**: Validate env vars via Zod at bootstrap; block destructive SQL on `NODE_ENV === 'production'`.
- **Anti-Tampering**: Never add `@ts-ignore`, `eslint-disable`, `# type: ignore`, or weaken test assertions to fake green builds.
- **Caching & Streaming**: TanStack Query (`staleTime: 5m`, `gcTime: 10m`), cursor pagination (`take: 50`), TanStack Virtual for >500 rows, SSE for live telemetry.
- **Payment Webhooks**: Verify cryptographic signatures against `req.rawBody` + deduplicate event IDs (`SET ... EX 86400 NX`).
- **Personal Health Invariant (Mock Data)**: Strictly NO shrimp (`กุ้ง`), crab (`ปู`), or shellfish in any food/menu/recipe mock datasets; use safe alternatives (chicken, beef, salmon, pork, tofu, mushrooms).
- **Observability**: Sentry/OTLP + `x-request-id` trace correlation + structured JSON logs with PII redacted.
- **Clean Delivery**: `.gitattributes` `export-ignore` + `~/.gemini/templates/project-guardrails/export-clean-delivery.ps1`.
