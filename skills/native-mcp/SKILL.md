---
name: native-mcp
description: Enforce Native MCP Tool execution for Antigravity and ChatGPT multi-agent orchestration. Activates whenever the user types "/native-mcp" or requests native MCP execution without temporary scripts.
---

# Native MCP Tool Execution Protocol (`/native-mcp`)

Use this skill whenever the user triggers `/native-mcp` or mandates that multi-agent coordination (ChatGPT Lead <-> Antigravity DEV) must operate strictly through native MCP tools.

## Core Directives

1. **Strict Ban on Ad-hoc UI Scripting**:
   - You are **STRICTLY FORBIDDEN** from creating temporary Python scripts that hijack OS input (`user32.SetCursorPos`, `mouse_event`, `AttachThreadInput`, `keybd_event`).
   - You MUST NOT freeze the user's screen or interfere with active windows.

2. **Mandatory Native MCP Tool Usage**:
   - Whenever coordinating with Lead Agent (ChatGPT) or DEV Agent (Antigravity), you MUST invoke tools via `call_mcp_tool` targeting `ServerName: "antigravity-mcp"`:
     * `dispatch_lead_task`: Dispatch architectural specs and directives to DEV.
     * `poll_dev_report`: Check status and retrieve execution reports from DEV.
     * `send_lead_feedback`: Return Lead Architect review or approval back to DEV.
     * `get_team_status`: Inspect connection state of workspace companion and active tasks.
     * `pm_task_control`: Lifecycle control for multi-agent workflows.

3. **Background IPC Transport**:
   - All tasks and reports flow through the companion background pipe (`\\.\pipe\antigravity_workspace_companion`).
   - The user remains 100% free to use their mouse, keyboard, and other applications uninterrupted.
