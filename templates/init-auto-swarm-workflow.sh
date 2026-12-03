#!/usr/bin/env bash
# Antigravity Auto-Swarm Agent Workflow Initializer (macOS / Linux)
# Source: https://github.com/strongerea-ops/Antigravity-Agent-Workflow-with-Auto-Swarm
set -e

TARGET_DIR="${1:-$(pwd)}"
LANG_ARG="${2:-}"
FORCE_FLAG="${3:-}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$HOME/.gemini/templates/agent-workflow-auto-swarm"
if [ ! -d "$TEMPLATE_DIR" ]; then
    TEMPLATE_DIR="$SCRIPT_DIR/agent-workflow-auto-swarm"
fi

if [ ! -d "$TEMPLATE_DIR" ]; then
    echo "[ERROR] Auto-Swarm Workflow template directory not found at $TEMPLATE_DIR" >&2
    exit 1
fi

echo "=========================================================="
echo "  Initializing Auto-Swarm Agent Workflow in: $TARGET_DIR"
echo "=========================================================="

mkdir -p "$TARGET_DIR"

for item in AGENTS.md MANUAL_EN.md MANUAL_TH.md .agents artifacts; do
    SRC="$TEMPLATE_DIR/$item"
    DST="$TARGET_DIR/$item"
    if [ ! -e "$SRC" ]; then
        continue
    fi
    if [ -e "$DST" ] && [ "$FORCE_FLAG" != "--force" ]; then
        echo "[!] Skipped existing '$item' (pass --force as 3rd arg to overwrite)"
        continue
    fi
    cp -r "$SRC" "$DST"
    echo "[+] Installed $item"
done

echo "[+] Note: See MANUAL_TH.md and MANUAL_EN.md for full workflow documentation."

if [ ! -e "$TARGET_DIR/.gitignore" ] && [ -e "$TEMPLATE_DIR/.gitignore" ]; then
    cp "$TEMPLATE_DIR/.gitignore" "$TARGET_DIR/.gitignore"
    echo "[+] Created .gitignore"
elif [ -e "$TARGET_DIR/.gitignore" ]; then
    for entry in "backup/" ".agents/ck/last_alert.log" "__pycache__/"; do
        if ! grep -qxF "$entry" "$TARGET_DIR/.gitignore"; then
            printf "\n%s\n" "$entry" >> "$TARGET_DIR/.gitignore"
        fi
    done
fi

PYTHON_BIN="python3"
if ! command -v python3 >/dev/null 2>&1; then
    PYTHON_BIN="python"
fi

# Adjust hooks.json to use python3 if python is unavailable
if ! command -v python >/dev/null 2>&1 && command -v python3 >/dev/null 2>&1 && [ -f "$TARGET_DIR/.agents/hooks.json" ]; then
    sed -i.bak 's/"python scripts\//"python3 scripts\//g' "$TARGET_DIR/.agents/hooks.json" && rm -f "$TARGET_DIR/.agents/hooks.json.bak"
fi

cd "$TARGET_DIR"
if [ -n "$LANG_ARG" ] && [ -f ".agents/scripts/workflow_ops.py" ]; then
    "$PYTHON_BIN" .agents/scripts/workflow_ops.py set-language --lang "$LANG_ARG"
fi
if [ -f ".agents/scripts/verify_workflow.py" ]; then
    "$PYTHON_BIN" .agents/scripts/verify_workflow.py
fi

echo "=========================================================="
echo "  Auto-Swarm Agent Workflow Ready!"
echo "=========================================================="
