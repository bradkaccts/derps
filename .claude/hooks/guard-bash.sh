#!/usr/bin/env bash
# Blocks shell commands that could reach production, leak a secret, or bypass the review rules.
# Backstop only: CI, branch protection and the GitHub "production" environment are the real gates.
set -euo pipefail
cmd="$(jq -r '.tool_input.command // ""')"

block() { echo "Blocked by .claude/hooks/guard-bash.sh: $1" >&2; exit 2; }

# Remote databases and deploys happen only in CI.
grep -Eq 'supabase[[:space:]]+(db[[:space:]]+push|link|secrets|functions[[:space:]]+deploy)' <<<"$cmd" \
  && block "remote Supabase changes run only in CI (staging) or the release PR (production)."
grep -Eq -- '--db-url|--project-ref|postgres(ql)?://[^ ]*supabase\.co' <<<"$cmd" \
  && block "no direct connections to hosted databases."
grep -Eq 'eas[[:space:]]+(submit|secret|env)|--profile[[:space:]=]+production|--channel[[:space:]=]+production' <<<"$cmd" \
  && block "production builds, store submits and EAS secrets are Brad's or the release workflow's."

# Git rules: no pushes to main, no force, no skipping hooks.
grep -Eq 'git[[:space:]].*push.*(--force|[[:space:]]-f([[:space:]]|$)|--force-with-lease)' <<<"$cmd" \
  && block "never force-push."
grep -Eq 'git[[:space:]].*push[[:space:]]+[^ ]+[[:space:]]+(HEAD:)?main([[:space:]]|$)' <<<"$cmd" \
  && block "never push to main; open a pull request."
grep -Eq -- '--no-verify' <<<"$cmd" && block "never skip git hooks."

# Secrets.
grep -Eq '(^|[[:space:];|&])(cat|less|more|head|tail|bat|source|\.)[[:space:]]+[^ ]*\.env(\.local|\.[a-z]+\.local)?([[:space:]]|$)' <<<"$cmd" \
  && block "do not read .env files; use .env.example."
grep -Eq 'git[[:space:]]+add[[:space:]].*\.env([[:space:]]|$|\.local)' <<<"$cmd" \
  && block "never commit .env files."

exit 0
