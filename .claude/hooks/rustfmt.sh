#!/usr/bin/env bash
# PostToolUse hook: auto-format edited .rs files. Never blocks.
set -uo pipefail

fp="$(jq -r '.tool_input.file_path // empty')"

case "$fp" in
  *.rs) [ -f "$fp" ] && rustfmt --edition 2021 "$fp" >/dev/null 2>&1 ;;
esac
exit 0
