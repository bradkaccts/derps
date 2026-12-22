#!/usr/bin/env bash
# Blocks edits that would skip a test, weaken the privacy guard silently, or write a secret.
set -euo pipefail
input="$(cat)"
path="$(jq -r '.tool_input.file_path // ""' <<<"$input")"
new="$(jq -r '(.tool_input.new_string // .tool_input.content // "")' <<<"$input")"

block() { echo "Blocked by .claude/hooks/guard-edit.sh: $1" >&2; exit 2; }

case "$path" in
  */.env|*/.env.local|*/.env.*.local) block "never write .env files; add names to .env.example instead." ;;
esac

is_test=false
case "$path" in *.test.*|*.spec.*|*/tests/*|*/e2e/*|*/__tests__/*) is_test=true ;; esac
if $is_test && grep -Eq '(\b(it|test|describe)\.(skip|only)\(|\bxit\(|\bxdescribe\(|\bSELECT[[:space:]]+skip\(|\btodo_start\()' <<<"$new"; then
  block "tests are never skipped, focused or marked todo to get green (CLAUDE.md)."
fi

if grep -Eq '(sk_(live|test)_[A-Za-z0-9]{10,}|whsec_[A-Za-z0-9]{10,}|service_role[^\n]{0,40}eyJ[A-Za-z0-9_-]{20,}|-----BEGIN [A-Z ]*PRIVATE KEY-----)' <<<"$new"; then
  block "that looks like a secret. Secrets live in Supabase and EAS secret stores only."
fi

case "$path" in
  */supabase/tests/privacy/*)
    echo "Reminder: changes to the privacy guard tests wait for Brad. Label the PR needs-brad." >&2 ;;
esac
exit 0
