# How Claude Code builds Derps

Status: draft for Brad's review, 2026-12-22; revised 2026-12-23 for the Lovable-first screens (ADR 009).

This is the working loop for every Claude Code session on Derps. CLAUDE.md is the short rulebook; this file
is the longer how-to. If they disagree, CLAUDE.md wins and this file is fixed in the same pull request.

## The loop: one task, one session, one pull request

```mermaid
flowchart LR
  A[Pick next ready task<br/>docs/plan/status.md] --> B[Plan<br/>write plan in PR draft]
  B --> C[Tests first<br/>from Given/When/Then]
  C --> D[Build smallest thing<br/>that passes]
  D --> E[Local checks<br/>typecheck, lint, test, db test]
  E --> F[Review agents<br/>reviewer + security + UX]
  F -->|findings| D
  F --> G[Open PR<br/>template + screenshots]
  G --> H{CI green?}
  H -->|no| D
  H -->|yes| I{Waits for Brad?}
  I -->|no| J[Squash merge<br/>update status + changelog]
  I -->|yes| K[Ask Brad in PR<br/>start next unblocked task]
```

1. **Pick.** Open `docs/plan/status.md`. Take the first task whose state is `ready` and whose
   dependencies are all `done`. Set it to `in progress` with the branch name in the same first commit.
   If nothing is ready, say so in the session and stop: don't invent work.
2. **Check it is ready** (Definition of Ready, below). If not, write what's missing as a question in
   `status.md` under "Questions for Brad", mark the task `blocked`, and move to the next ready task.
3. **Plan.** Read the task's spec references. Write a short plan (files to touch, tests to add, risks) as
   the first part of the draft pull request's technical notes. For tasks marked **L** (large), stop after
   the plan and split the task into sub-tasks in `status.md` if it will exceed about 400 changed lines
   excluding generated files.
4. **Tests first.** Turn each Given / When / Then into a failing test at the right level (table below).
   Commit the failing tests on their own so the history shows red before green.
5. **Build** the smallest change that turns them green. Use only tokens, kit components and copy keys.
   No new dependencies without a line in the technical notes saying why; a new vendor or paid service waits
   for Brad.
6. **Local checks.** `pnpm typecheck && pnpm lint && pnpm test`, plus `supabase db reset && supabase test db`
   for anything touching `supabase/`. Re-run only what failed while fixing.
7. **Review.** Run the `reviewer` subagent on the diff. Run `security-reviewer` when the diff touches
   `supabase/`, auth, location, verification, moderation, Storage, secrets or analytics. Run `rls-tester` on
   any new or changed table or policy. Run `ux-checker` on any screen. Fix every finding marked must-fix;
   list the rest in the technical notes.
8. **Pull request.** Fill `.github/pull_request_template.md`. Screens get Android screenshots at default
   and 200% font size, light theme, plus one city theme. Add the plain-English summary to the top of
   `docs/changelog.md`.
9. **Merge or wait.** If CI is green and the change is not in "What waits for Brad" (CLAUDE.md), squash merge,
   set the task to `done` in `status.md`, and delete the branch. If it waits, label the PR `needs-brad`,
   set the task to `waiting on Brad`, and start the next task that doesn't depend on it.

## New features after v1

Every feature members can see follows ADR 010: Brad designs it in Lovable, runs user tests, and signs off.
Then Claude Code updates the spec and backlog from what the tests changed, runs a named-screen handoff,
and builds the -api and -ui tasks through this loop. A feature task isn't ready until that sign-off is in
`status.md`.

## Definition of Ready

A task can start when all of these are true:

- Its dependencies in the plan are `done` (merged), not just open.
- Every screen it touches is in the approved Lovable baseline (`docs/design/lovable-baseline/`) and has a UX spec entry. Before handoff, no -ui task is ready. -api tasks don't need a screen.
- Every table, function, route, string and event it needs is in the technical spec, or the task itself is
  to add it.
- Any outside account it needs exists (the plan lists these as Brad's to-dos with the week they're needed).
- Its acceptance criteria are testable as written.

## Which test goes where

| Kind of rule | Test | Lives in |
| --- | --- | --- |
| Matching, scoring, filters, reasons | Vitest | `packages/engine/src/**/*.test.ts` |
| Who can read or write a row | pgTAP, one file per table, all 8 identities | `supabase/tests/rls/` |
| No coordinates reach a member | pgTAP and response scan | `supabase/tests/privacy/`, `supabase/functions/deck/test.ts` |
| Database function behaviour | pgTAP | `supabase/tests/functions/` |
| Edge function behaviour | Deno test with a local stack | `supabase/functions/<name>/test.ts` |
| Component look and accessibility | Jest + React Native Testing Library | `apps/mobile/src/ui/**/*.test.tsx` |
| Screen behaviour and states | Jest + RNTL with a mocked API layer | `apps/mobile/app/**/__tests__/` |
| Whole journeys on a real build | Maestro, nightly and on release PRs | `apps/mobile/e2e/*.yaml` |
| Portal screens | Vitest + Testing Library; Playwright smoke | `apps/portal/src/**` |

## Guardrails and how they are enforced

Rules hold only if something enforces them. Most of these run in CI, because a cloud session may not load
the repo's local Claude Code hooks.

| Rule | Enforced by |
| --- | --- |
| No push to `main`, no force-push | GitHub branch protection (F-2) |
| Checks must pass before merge | Required status checks (F-2) |
| Never commit `.env` or a secret | `.gitignore`, gitleaks in CI, Claude Code deny rules and pre-commit hook |
| No coordinates to members | Privacy guard tests, required check |
| RLS on every table | pgTAP test that lists every table in `public` and fails if any lacks RLS or a test file |
| Stale generated DB types | CI regenerates and diffs |
| No raw strings, colours or font sizes in screens | ESLint rules, required check |
| Unknown analytics events | Jest test against the catalog |
| Production changes only from a release PR | GitHub environment `production` with Brad as required reviewer; Claude Code deny rules for production commands |
| Tests never skipped | ESLint `no-focused-tests` / `no-disabled-tests`, a grep for `.skip`, `xit`, `SKIP` in pgTAP; required check |

## Subagents and skills in this repo

| Name | Kind | When |
| --- | --- | --- |
| `reviewer` | Subagent (read-only) | Every PR, before marking ready |
| `security-reviewer` | Subagent (read-only) | Anything touching `supabase/`, auth, location, verification, moderation, Storage, secrets, analytics |
| `rls-tester` | Subagent | New or changed tables and policies: writes the missing pgTAP cells |
| `ux-checker` | Subagent (read-only) | Screens: compares against the Lovable baseline, UX spec, tokens and copy deck |
| `start-task` | Skill | Beginning of every session |
| `new-migration` | Skill | Any schema change |
| `new-screen` | Skill | Any screen |
| `new-edge-function` | Skill | Any edge function |
| `open-pr` | Skill | End of every task |

## When Claude Code stops and asks

Ask Brad in the PR (label `needs-brad`) or in `status.md` "Questions for Brad", then keep working on
something unblocked:

- The Lovable baseline and the UX spec disagree, or neither covers a state the screen needs.
- A Lovable screen needs data or an action the backend doesn't offer, or the reverse.
- A test from the spec can't pass without changing the spec.
- A task needs a vendor, permission, paid plan or account that isn't set up.
- An ADR seems wrong (write a proposed ADR instead of working around it).
- Anything that would touch production outside a release PR.

Never: skip or weaken a test, loosen a security rule to make something work, hard-code a secret, add seed
data to production, or merge a change that waits for Brad.

## Session hygiene

- Start each session with the `start-task` skill. It reads CLAUDE.md, `status.md`, the task's spec
  references and the last three changelog entries.
- Keep each session to one task. If context runs long, commit, push, write where you are in the PR's
  technical notes, and continue in a fresh session from there.
- Update `status.md` in the same PR as the work, so the plan never drifts from `main`.
- Weekly (Mondays), open a docs-only PR that refreshes `status.md`'s summary and lists the week's
  merged tasks in plain English for Brad.
