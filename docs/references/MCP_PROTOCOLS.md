# Detailed MCP Operational Protocols (On-Demand Reference)

> Read only the section matching the MCP server you are about to invoke. Always verify the target MCP server is active in `<mcp_servers>` or `mcp_config.json` before calling.

## 1. Floot Cloud App Connector Protocol (`floot`)
1. **Serverless Cloud Runtime**: Builds, TypeScript compilation, PostgreSQL, auth, email, storage, and preview hosting execute on Floot cloud servers. Zero local servers, CLI, or repo cloning.
2. **Build Action Metering**: 1 tool call = 1 build action (100/24h free tier). Failed/cancelled calls cost 0. Always-free tools (0 actions): `list_projects`, `get_job_status`, `get_publish_status`, `get_preview_url`, `cancel_request`, `unpublish_app`.
3. **Credit Guardrails**: Only `generate_image` consumes Floot credits. No tool can buy credits or change plans.
4. **Zero Credential Exposure**: Never ask for or pass third-party API keys (Stripe, OpenAI, SendGrid) in chat. Call `request_external_resource` for secure browser entry on `floot.com`.
5. **Browser-Only Boundaries**: App Store connections, custom domain DNS completion (1h expiry), and full code ZIP downloads are completed on `floot.com`.

## 2. REA Reverse Engineering Protocol (`rea`)
1. **Local & Non-Destructive**: All binary/application inspections run locally without exfiltration. Static analysis does not execute target binaries.
2. **Evidence-Backed Claims**: Every architectural deduction, decompilation insight, or recovered route must cite exact offsets, signatures, exports, or traces from REA tools (`inspect-binary-layout`, `analyze-javascript-application`, `inspect-artifact`).
3. **Source vs. Binary Boundary**: Use normal repo tools for ordinary source code; invoke `rea` only for compiled/shipped artifacts or uninstrumented runtime behavior.

## 3. Stealth Browser MCP Protocol (`stealth-browser-mcp`)
1. **Lifecycle Management**: Start with `spawn_browser`, track `instance_id`, and always call `close_instance` on completion.
2. **Pre-Document Scripts**: Apply `add_script_to_evaluate_on_new_document` before navigating against anti-bot checks.
3. **Observation-Before-Action**: Query DOM (`query_elements`) and verify selector stability before `click_element`, `type_text`, or `press_key`.

## 4. OpenExecutive MCP Protocol (`open-executive`)
1. **Specialist Domain Routing**: Target explicit executive roles via `consult_specialist` (`cfo`, `cmo`, `coo`, `cpo`, `cso`, `gc`, `chro`, `sales`, `board_comms`, `triage`).
2. **Knowledge Retrieval**: Call `search_knowledge` before organizational recommendations. Mutations to external state require explicit approval.

## 5. Mobile MCP Protocol (`mobile-mcp`)
1. **Device Enumeration**: Call `mobile_list_available_devices` first to detect `adb` / `xcrun simctl` targets.
2. **Accessibility-First**: Prefer `mobile_list_elements_on_screen` over blind coordinate tapping or heavy screenshots.
3. **Element-Center Interaction**: Tap the center coordinates of bounding boxes and verify state changes. Release cloud devices (`mobile_release_remote_device`) when done.

## 6. x64dbg MCP Protocol (`x64dbg`)
1. **Always Check State**: Call `GetDebugState` (`PAUSED`, `RUNNING`, `NO_TARGET`) before memory reads, stepping, or disassembly.
2. **Running Targets**: Call `PauseDebug` or set API breakpoints before resuming; do not fall back to static-only guesses.
3. **Address Resolution**: Resolve expressions/symbols with `EvalExpression` before reading memory or setting breakpoints.
4. **Autonomous Lifecycle (Zero-Manual-Auth)**: Auto-probe ports `9094` (x64) / `9095` (x32), inject bearer config into `~/.gemini/config/mcp_config.json` only during active debugging if required, and remove it immediately on completion so offline startup never aborts.
