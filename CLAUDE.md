# CLAUDE.md — how Claude Code works on Derps

Derps is a native Android-first app (Expo / React Native) that helps dog and cat owners in
Ventura County find Packs (local groups), match their pets one to one (Derpdates) and meet in
real life. Tagline: "Let your pet make the first move." Brad Kerr is the product owner.
Claude Code is the developer.

## Read first

| What | Where |
|---|---|
| Product requirements (approved) | `docs/spec/01-product-requirements.md` |
| UX spec, screens S-01..S-43, portal P-01..P-07 | `docs/spec/02-ux-spec.md` |
| Approved screens: Lovable baseline (after handoff), Dec 12 mockups (before) | `docs/design/lovable-baseline/`, `docs/design/mockups/`, `docs/design/README.md` |
| Architecture and data model | `docs/spec/03-architecture.md` |
| Testing, CI, releases, review rules, Definition of Done | `docs/spec/04-quality-and-delivery.md` |
| Ordered backlog with acceptance criteria | `docs/spec/05-backlog.md` |
| Technical spec: schema, security rules matrix, API contracts, routes, tokens, copy, events, secrets, seed | `docs/spec/06-technical-spec.md` |
| How each session works (the loop, Definition of Ready, review agents) | `docs/plan/01-agentic-workflow.md` |
| Task-by-task implementation plan, milestones M0 to M6 | `docs/plan/02-implementation-plan.md` |
| Lovable handoff runbook and arrival checks | `docs/plan/03-lovable-handoff.md` |
| Live build status, next ready task, questions for Brad | `docs/plan/status.md` |
| Decisions already made — do not reopen | `docs/adr/` |
| Plain-English history of every change | `docs/changelog.md` |

The living versions of the spec are Claude Docs (links in `docs/README.md`). If the repo copy and the
living doc disagree, ask Brad which wins, then update the repo copy in the same pull request.

## Hard gate

**Lovable first, then plumbing (ADR 009 and ADR 010, Dec 23, 2026).** This is the default for v1 and every
later feature members can see: Brad designs the screens in Lovable with sample data, runs user tests on
that build, and posts "The Lovable screens are approved". Before that sign-off, write no app or backend
code for the feature; you may draft test scripts, summarise tester notes and update the spec when Brad
asks. After sign-off, do the handoff (H-1 for v1, a named-screen handoff later; see
`docs/plan/03-lovable-handoff.md`), then build the backend and wire the screens. Work members can't see
(security fixes, performance, infrastructure, the staff portal) and bug fixes in approved screens don't
need a Lovable round. After
handoff, the baseline in `docs/design/lovable-baseline/` plus the UX spec is the visual source of truth
(replacing the Dec 12 mockups). Keep the screens exactly as approved; any visible difference waits for
Brad. Never sync or push to the Lovable repository.

## How to work

1. Start every session with the `start-task` skill. It takes the next `ready` task from
   `docs/plan/status.md` (tasks follow `docs/plan/02-implementation-plan.md`, which splits the backlog
   stories). One task per session, branch and pull request. Branch name: the task ID plus a slug, e.g.
   `pk-3-join-pack`. Don't start the build until `status.md` says Brad has approved the plan.
2. Write the failing tests from the story's Given / When / Then criteria first.
3. Build the smallest thing that passes. Match the Lovable baseline and UX spec exactly; use only design
   tokens and copy-deck strings.
4. Run the checks locally (see Commands). Then do a separate review pass over your own diff
   (correctness, security rules, these conventions) and fix what you find. Run a security review
   pass on anything touching auth, security rules, location, verification or moderation.
5. Open the pull request using `.github/pull_request_template.md`. The first section is plain
   English a non-developer can follow: no file names, no jargon.
6. Add the same plain-English summary to the top of `docs/changelog.md`.
7. Merge yourself when all checks are green **unless** the change is in the "waits for Brad" list.
   Update `docs/plan/status.md` in the same pull request.

Tools for this loop live in `.claude/`: skills `start-task`, `new-migration`, `new-screen`,
`new-edge-function`, `open-pr`; review subagents `reviewer`, `security-reviewer`, `rls-tester`,
`ux-checker`; and guard hooks that block production commands, force-pushes, `.env` access and skipped
tests. Cloud sessions may not load hooks, so CI and branch protection are the real gates; never rely on a
hook to catch something you should not do.

## What waits for Brad

Merge on your own when checks pass, except for these, which need Brad's approval in the pull request:

- A visible UX difference from the approved Lovable baseline or UX spec: new screen, changed flow, changed
  meaning of copy, a new notification, a changed celebration or animation.
- Any change that loosens a security rule, or touches the privacy guard tests.
- A new vendor, paid service, or new phone permission.
- A production database migration or production release.
- Anything that contradicts an ADR (write a new ADR proposing the change instead).

When unsure which bucket a change falls into, treat it as one that waits. Typo fixes that follow
the copy deck don't wait.

## Non-negotiables

- **Location privacy.** No member's coordinates ever reach another member's phone. Exact points live
  only in `private.pet_locations`, snapped to ~500 m. Members see distance bands
  (under 1 mile, 1–3, 3–5, 5–10, 10+) and neighbourhood names. The privacy guard tests must stay green
  and must never be skipped or weakened.
- **Row-level security on every table, default-deny.** Every new table ships with pgTAP tests for each
  role: signed out, member, other member, blocked member, viewer, moderator, senior moderator, admin.
- **Verification gate in the database.** Messages, Pack posts, Pack Walks, RSVPs and meetup proposals
  require a verified profile, enforced by a security rule, not just the app.
- **No ID images.** Stripe Identity holds documents and selfies. Derps stores status, date, 18+ result
  and the Stripe reference only.
- **Secrets.** The publishable key is the only key in the app. Service keys and vendor secrets go in
  Supabase and EAS secret stores, never in the repo. Never commit `.env`.
- **No fake pets in production.** Seed data is for local and staging only.
- **Staff actions are audited** in the same transaction as the action. The audit log is append-only.
- **Dogs and cats only.** Adoption stays behind its feature flag until its own phase.
- **Tests:** never skip, disable or quarantine a test to get green. A flaky test is fixed or deleted the
  same day. Every bug fix starts with a failing test.
- **Production:** never run ad-hoc changes against production. Migrations go through the release PR.

## Stack and layout

pnpm workspace (ADR 003):

```
apps/mobile      Expo, React Native, TypeScript, Expo Router, TanStack Query, Reanimated
apps/portal      Trust and Safety portal: Vite, React, shadcn/ui
packages/engine  matching engine (pure TS, Vitest) — moved from src/lib/playdates
packages/shared  generated DB types, design tokens, copy strings
supabase/        migrations (only schema source), functions (Deno), tests (pgTAP), seed.sql
docs/            spec, ADRs, design, changelog, runbooks
```

Backend: Supabase only (ADR 002), US West region. Environments: local (Supabase CLI), staging
(free hosted project, auto-deployed on merge), production (Pro, Brad approves).

## Commands

These are the target commands once F-1 and F-2 land. Keep this list accurate as you build.

```
pnpm install
pnpm typecheck            # tsc across packages
pnpm lint                 # eslint + prettier
pnpm test                 # engine (vitest) + app (jest)
supabase start            # local backend
supabase db reset         # apply all migrations from empty + seed
supabase test db          # pgTAP security and privacy tests
pnpm --filter mobile start
```

## Conventions

- TypeScript strict everywhere. No `any` without a comment saying why.
- Database types are generated from the schema (`supabase gen types`); CI fails if they are stale.
- Server-side logic that needs other members' data, secrets, or trust decisions runs in edge
  functions or database functions, never on the phone.
- Vendors sit behind one small module each (`verification`, `push`, `analytics`, `errors`) so they
  can be swapped.
- Every screen handles loading, empty, error and offline states.
- Accessibility: labels on every control, 48×48 dp touch targets, AA contrast on every city theme,
  text scaling to 200%, `prefers-reduced-motion` respected.
- Analytics events carry an anonymous member ID only — no names, emails, phones or locations.
- Copy: friends-first with a wink. Never too techy, never too cutesy. Safety copy is calmer.
- Migrations are forward-only and must work with the previous app version (add columns first,
  remove a release later).

## Writing for Brad

Brad reads pull requests and the changelog, not code. Write the plain-English part like a short
note to a smart friend: what changed for members, why, and anything he should try on his phone.
Keep jargon in the "Technical notes" section.
