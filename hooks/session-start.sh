#!/usr/bin/env bash
# SessionStart hook for opus-sonnet-workflow plugin

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
PLUGIN_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# Detect current model from environment or default
model_hint=""
if [ -n "${CLAUDE_MODEL:-}" ]; then
    case "$CLAUDE_MODEL" in
        *opus*) model_hint="You are running as OPUS (planner). Write plans, don't write implementation code directly." ;;
        *sonnet*) model_hint="You are running as SONNET (executor). Look for plan files in .claude/plans/ and execute them when asked." ;;
        *) model_hint="Model tier not detected. Ask the user if this is a planning or execution session." ;;
    esac
fi

escape_for_json() {
    local s="$1"
    s="${s//\\/\\\\}"
    s="${s//\"/\\\"}"
    s="${s//$'\n'/\\n}"
    s="${s//$'\r'/\\r}"
    s="${s//$'\t'/\\t}"
    printf '%s' "$s"
}

# Check for pending plans
plans_hint=""
if [ -d ".claude/plans" ]; then
    plan_count=$(find .claude/plans -name "*.md" ! -name "*-blockers.md" 2>/dev/null | wc -l)
    blocker_count=$(find .claude/plans -name "*-blockers.md" 2>/dev/null | wc -l)
    if [ "$plan_count" -gt 0 ]; then
        plans_hint="There are ${plan_count} plan file(s) in .claude/plans/."
        if [ "$blocker_count" -gt 0 ]; then
            plans_hint="${plans_hint} ${blocker_count} have blockers needing Opus review."
        fi
    fi
fi

model_escaped=$(escape_for_json "$model_hint")
plans_escaped=$(escape_for_json "$plans_hint")

session_context="Opus-Sonnet Workflow plugin is active. ${model_escaped} ${plans_escaped} Use /plan to write a new plan or /execute-opus-plan to execute an existing one."

cat <<EOF
{
  "additional_context": "${session_context}",
  "hookSpecificOutput": {
    "hookEventName": "SessionStart",
    "additionalContext": "${session_context}"
  }
}
EOF

exit 0
