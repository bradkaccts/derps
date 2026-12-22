#!/usr/bin/env bash
# Formats the file Claude just edited, if the workspace tools are installed. Never blocks.
path="$(jq -r '.tool_input.file_path // ""')"
[ -n "$path" ] && [ -f "$path" ] || exit 0
case "$path" in
  *.ts|*.tsx|*.js|*.jsx|*.json|*.md|*.yml|*.yaml|*.css)
    if [ -x "${CLAUDE_PROJECT_DIR:-.}/node_modules/.bin/prettier" ]; then
      "${CLAUDE_PROJECT_DIR:-.}/node_modules/.bin/prettier" --write --log-level warn "$path" >/dev/null 2>&1 || true
    fi ;;
esac
exit 0
