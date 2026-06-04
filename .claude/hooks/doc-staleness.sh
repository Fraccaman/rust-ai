#!/usr/bin/env bash
# Advisory PostToolUse hook: when a code file under the workspace is edited,
# remind Claude that README.md / AGENTS.md may be stale.
# Non-blocking: only injects context, never stops the session.

set -euo pipefail

WORKSPACE="${CLAUDE_PROJECT_DIR:-$(pwd)}"

# Read hook payload from stdin.
payload="$(cat)"
fp="$(printf '%s' "$payload" | jq -r '.tool_input.file_path // empty')"

# No file path -> nothing to do.
[ -z "$fp" ] && exit 0

# Only care about files inside the workspace.
case "$fp" in
  "$WORKSPACE"/*) ;;
  *) exit 0 ;;
esac

base="$(basename "$fp")"

# Skip the docs themselves and non-code files.
case "$base" in
  README.md|AGENTS.md|CLAUDE.md) exit 0 ;;
esac

# Treat these extensions as code worth tracking.
case "$base" in
  *.rs|*.py|*.ts|*.tsx|*.js|*.jsx|*.go|*.toml|Dockerfile|*.Dockerfile|*.yml|*.yaml|*.sh) ;;
  *) exit 0 ;;
esac

msg="Code file changed: ${fp}. If this affects layout, build/dev commands, or deployment, update README.md (layout, recipes) or AGENTS.md (agent rules) in ${WORKSPACE}. Advisory only — skip if not relevant."

jq -n --arg ctx "$msg" '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $ctx}}'
exit 0
