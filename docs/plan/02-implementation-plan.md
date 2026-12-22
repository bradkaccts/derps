# Derps v1 implementation plan

Status: draft for Brad's review, 2026-12-22. Follows the approved roadmap
(https://claude.ai/artifact/DDeMj8UwxMW1vgwXKGZLeu). Week 1 is the week Brad approves this plan.

Every task below is one branch and one pull request, worked with the loop in
[01-agentic-workflow.md](01-agentic-workflow.md). Story IDs match [the backlog](../spec/05-backlog.md),
whose Given / When / Then criteria are the acceptance tests. Large stories are split into lettered tasks
(F-3a, F-3b…). Schema, API, routes, copy keys and events come from the
[technical spec](../spec/06-technical-spec.md) (cited as TS §n).

Live progress lives in [status.md](status.md), not here.

## Milestones at a glance

| Milestone | Weeks | Goal | Exit check |
| --- | --- | --- | --- |
| M0 Foundations | 1–2 | Repo, CI, database baseline, design kit, test builds | A blank app with the Derps look installs on Brad's phone from CI; privacy guard green |
| M1 Get started | 3–4 | Sign-in, pets, home area, verification, account | Brad signs up, adds pets and gets verified on staging |
| M2 Packs | 5–7 | Packs home, join, chat, photos, Pack Walks | Brad joins a Pack and RSVPs to a walk |
| M3 Derpdates and chat | 8–9 | Quiz, deck, match moment, match chat | Two test accounts match and chat |
| M4 Meetups and notifications | 10–11 | Propose, remind, check in, feedback, push | A match becomes a checked-in meetup with push all the way |
| M5 Trust and Safety portal | 8–11, parallel | Reports, actions, appeals, audit | Brad handles a report end to end from the portal |
| M6 Beta and launch | 12–15 | Hardening, production, store listing, closed beta | Live on Google Play in Ventura County, about week 16 |

```mermaid
gantt
  dateFormat  X
  axisFormat  W%s
  section App and backend
  M0 Foundations         :m0, 1, 2w
  M1 Get started         :m1, after m0, 2w
  M2 Packs               :m2, after m1, 3w
  M3 Derpdates and chat  :m3, after m2, 2w
  M4 Meetups and push    :m4, after m3, 2w
  M6 Beta and launch     :m6, after m4, 4w
  section Portal
  M5 Trust and Safety    :m5, 8, 4w
```

## Lanes

Tasks in different lanes can run in parallel sessions once their dependencies are merged. One session per
lane at a time, so two sessions never edit the same migration or screen.

- **DB**: migrations, security rules, database functions, pgTAP.
- **FN**: edge functions and integrations.
- **APP**: Expo screens and the component kit.
- **OPS**: CI, environments, builds, portal shell.
- **PORTAL**: Trust and Safety portal screens (M5).

Gate column: **auto** = Claude Code merges when green. **Brad** = waits for Brad's approval in the PR, with the
reason. Size: S under a day, M one to two days, L three days or more (split further at planning if needed).

## M0 Foundations (weeks 1–2)

| Task | What | Depends on | Lane | Size | Spec | Tests first | Gate |
| --- | --- | --- | --- | --- | --- | --- | --- |
| F-1a | Push Lovable app to `legacy/lovable-web`; pnpm workspace with `apps/mobile`, `apps/portal`, `packages/engine`, `packages/shared`; move engine from `src/lib/playdates` | — | OPS | M | ADR 003 | Existing 77 engine tests run from the new package unchanged | auto |
| F-1b | Remove `.env`, add `.env.example`, git-ignore env files, gitleaks config | F-1a | OPS | S | TS §13 | Secret scan finds nothing on the tree | auto |
| F-2 | GitHub Actions: typecheck, lint, unit, pgTAP, secret scan, dependency audit, iOS simulator build (non-blocking until M6); branch protection on `main` | F-1b | OPS | M | Quality doc: CI | A PR with a failing test is blocked; run time under 10 min | auto |
| F-3a | Baseline migration part 1: enums, helper functions, reworked kept tables, `public_profiles` view, `private` schema | F-2 | DB | L | TS §1–2, ADR 004, 007 | pgTAP: tables and columns exist, helpers return expected values | auto |
| F-3b | Baseline migration part 2: all new tables, RLS policies, Storage buckets, audit log append-only trigger | F-3a | DB | L | TS §2, §3, §16 | pgTAP: RLS on for every table; audit log rejects update and delete | auto |
| F-3c | RLS matrix suite for all 8 identities, privacy guard tests, "every table has RLS and a test file" meta-test | F-3b | DB | L | TS §3 | This task is the tests | **Brad**: creates the privacy guard tests |
| F-3d | `seed.sql` and `testIds.ts`; remove `drizzle/` | F-3b | DB | M | TS §14 | Seed loads; counts match TS §14 | auto |
| F-4 | Staging deploy on merge (migrations, functions, seed) | F-3d, Brad's staging project | OPS | S | Arch: environments | Workflow dry run against local; then first real deploy | auto |
| F-5a | Expo app shell: Expo SDK 58 (current stable; 59 is in beta), Expo Router tabs, fonts, tokens, city themes, contrast test | F-1a | APP | M | TS §9–10, design README | Contrast test across all themes; tab bar snapshot | auto (built to mockup) |
| F-5b | Component kit, dev kit route, Mascot, Celebration, copy deck seeded from mockups, `no-raw-text` and token lint rules | F-5a | APP | L | TS §10–11 | One a11y + snapshot test per component | auto (built to mockup) |
| F-5c | EAS profiles; preview builds to Play internal testing on merge, or an EAS internal-distribution install link until the Play account is ready; OTA `preview` channel | F-5a, F-2 | OPS | M | Quality doc: releases | Build job succeeds; Brad installs | auto |
| F-6 | Sentry and PostHog behind `errors` and `analytics` modules; `useFlag()` from `feature_flags`; event catalog test | F-5a, F-3b | APP | M | TS §8, §12, ADR 008 | Unknown event fails test; flag off hides a dummy feature; Sentry event has no PII | **Brad**: new vendors (already chosen in ADR 008, so a quick yes) |

M0 parallel picture: OPS does F-1a → F-1b → F-2 → F-4 and F-5c; DB does F-3a → F-3d; APP starts F-5a as soon as
F-1a merges.

## M1 Get started (weeks 3–4)

| Task | What | Depends on | Lane | Size | Spec | Gate |
| --- | --- | --- | --- | --- | --- | --- |
| GS-1 | S-01 Welcome and guest browsing of Packs (read-only, signed out) | F-5b, F-3d | APP | M | TS §9, `suggested_packs` signed out | auto |
| GS-2 | S-03 Sign in with Google and email code; secure session storage | F-4, F-5b, Brad's Google OAuth client | APP | M | Arch: security | auto |
| GS-3 | S-04 Age and terms gate; `accept_terms()` | GS-2 | DB + APP | M | TS §4 | auto |
| GS-4 | S-05 Add a pet, camera first; EXIF strip on phone and `strip-exif` function | GS-3 | APP + FN | L | TS §2 pets, §5, §16 | **Brad**: camera and photo permission |
| GS-5 | S-02 Home area; `set_home_area()` snapping; city theme switch | GS-3 | DB + APP | M | TS §4, Arch: location privacy | **Brad**: location permission; security review required |
| GS-6 | S-06 Verify with Stripe Identity; `verification-session`, `verification-webhook` | GS-3, Brad's Stripe sandbox | FN + APP | L | TS §5, ADR 006 | **Brad**: vendor SDK and camera use; security review required |
| GS-7 | S-40 Me, S-41 Settings shell, delete account, export data | GS-4 | APP + FN | M | TS §5 | auto; security review required |

## M2 Packs (weeks 5–7)

| Task | What | Depends on | Lane | Size | Spec | Gate |
| --- | --- | --- | --- | --- | --- | --- |
| PK-1 | Regions, neighbourhoods, founding Packs data and admin functions | F-3d | DB | M | TS §2, §4 `admin_upsert_*` | auto |
| PK-2 | S-10 Packs home with suggestions; `suggested_packs()` ranking | PK-1, GS-5 | DB + APP | M | TS §4 | auto |
| PK-3 | S-11 Find Packs, S-12 Pack detail, join and leave | PK-2 | APP | M | TS §4 `join_pack` | auto |
| PK-4 | S-13 Pack chat with Realtime, outbox, `message-safety` trigger | PK-3, GS-6 | DB + APP | L | TS §2, §15 | auto; security review required |
| PK-5 | Pack photo wall on S-12 | PK-3, GS-4 | APP | M | TS §16 | auto |
| PK-6 | S-14 Pack Walk detail, S-15 Plan a Pack Walk, RSVP, check-in, venue picker | PK-3, GS-6 | DB + APP | L | TS §4 `rsvp_walk` | auto |

## M3 Derpdates and chat (weeks 8–9)

| Task | What | Depends on | Lane | Size | Spec | Gate |
| --- | --- | --- | --- | --- | --- | --- |
| DD-A | S-20 Quiz (dog and cat), S-21 Vibe Card | GS-4 | APP | M | Engine `quiz.ts`, `vibe-card.ts` | auto |
| DD-B1 | `find_candidates()` with PostGIS, both-way hard filters, blocks, swipe history | PK-1, GS-5 | DB | L | TS §4, ADR 005 | auto; security review required |
| DD-B2 | `deck` edge function: engine scoring, reasons, distance bands, privacy response scan | DD-B1 | FN | M | TS §5 | **Brad**: adds a privacy guard test |
| DD-B3 | S-22 Deck, S-23 Pet profile, S-25 Filters, honest empty states | DD-B2, DD-A | APP | L | TS §9, §15 | auto |
| DD-C | Swipe, Boop, undo; `swipe()`, `undo_swipe()`, rate limits | DD-B3 | DB + APP | M | TS §4, §7 | auto |
| DD-D | S-24 Match moment with falling treats | DD-C | APP | S | Mockup S-24 | auto |
| DD-E | S-30 Inbox, S-31 Match chat, photos, contact blur and share, unmatch, expiry job | DD-D, PK-4 | DB + APP | L | TS §4, §17 | auto; security review required |

## M4 Meetups and notifications (weeks 10–11)

| Task | What | Depends on | Lane | Size | Spec | Gate |
| --- | --- | --- | --- | --- | --- | --- |
| MT-1 | S-32 Propose a meetup from chat; accept, decline, counter | DD-E | DB + APP | M | TS §4 | auto |
| MT-2 | S-33 Meetup card, add to calendar, reminder job, check-in | MT-1 | DB + APP | M | TS §4, §17 | **Brad**: calendar permission |
| MT-3 | Private feedback, trust score, Pals | MT-2 | DB + APP | M | TS §4 `submit_feedback` | auto; security review required |
| MT-4 | Push: tokens, `notify` function, database webhooks, deep links | MT-1, PK-6 | FN + APP | L | TS §5, §9 | **Brad**: notification permission and new notifications |
| MT-5 | S-41 Notification settings and quiet hours | MT-4 | APP | S | TS §2 `notification_prefs` | auto |
| MT-6 | S-42 Safety Center | F-5b | APP | S | Mockup S-42 | auto |

## M5 Trust and Safety portal (weeks 8–11, parallel)

Can start once M1 is done. Runs in the PORTAL lane, plus DB for the staff functions.

| Task | What | Depends on | Lane | Size | Spec | Gate |
| --- | --- | --- | --- | --- | --- | --- |
| TS-A | In-app report and block sheets from profile, pet, messages, Pack posts, meetups | GS-6 | DB + APP | M | TS §4 `report_content`, `block_member` | auto; security review required |
| TS-B | Portal shell (Vite, React, shadcn/ui), staff sign-in with two-factor, role routing | F-3c | PORTAL | M | TS §3 | auto; security review required |
| TS-C | P-02 Report queue, P-03 report detail | TS-B, TS-A | PORTAL | M | TS §4 | auto |
| TS-D | P-04 Member view, audited ID-record view | TS-C | DB + PORTAL | M | TS §4 `staff_*` | auto; security review required |
| TS-E | P-05 Actions with `moderate()`, restrictions and audit in one transaction | TS-D | DB + PORTAL | L | TS §4 | auto; security review required |
| TS-F | P-06 Appeals in portal and in app | TS-E | DB + PORTAL + APP | M | TS §4 | auto |
| TS-G | Audit log screen and export | TS-E | PORTAL | S | TS §2 | auto |
| TS-H | P-07 Admin: staff roles, regions, founding Packs, flags, rate limits | TS-E, PK-1 | DB + PORTAL | M | TS §4 | auto; security review required |

Portal hosting: a free static host is needed by week 9 (Brad to-do). Until then the portal runs locally
against staging.

## M6 Beta and launch (weeks 12–15)

| Task | What | Depends on | Lane | Size | Gate |
| --- | --- | --- | --- | --- | --- |
| LA-1 | Quality pass: Maestro journeys for every M1–M4 exit check, accessibility sweep at 200% text, offline sweep, performance budget (cold start under 3 s on a mid-range Android) | M4 | APP | L | auto |
| LA-2 | Success metrics dashboard in PostHog from the event catalog | F-6, M4 | OPS | S | auto |
| LA-3 | Production Supabase (Pro, US West), production EAS profile, first release PR | LA-1, Brad's Pro project | OPS | M | **Brad**: production migration and release |
| LA-4 | Play listing, screenshots, data safety form, privacy policy and terms pages | LA-1, trademark search clear | OPS | M | **Brad**: store listing and policy text |
| LA-5 | Closed Ventura beta: founding Packs live, feedback form, daily crash and report review | LA-3, LA-4 | OPS | 2 weeks | **Brad**: closed track release |
| LA-6 | Launch: staged rollout 10% → 50% → 100% | LA-5 exit | OPS | S | **Brad**: production rollout |

iPhone follows about 4 weeks after Android is stable (roadmap weeks 17–20). It is planned separately once
Brad has an Apple developer account; CI keeps the iOS simulator build green the whole way so nothing rots.

## Brad's to-dos

| Needed by | To-do | Unblocks |
| --- | --- | --- |
| Week 1 | Approve this plan and the technical spec | Everything |
| Week 1 | Start the Google Play business account (needs a D-U-N-S number, which can take a few weeks) | F-5c Play track (an install link works until then) |
| Week 1 | Start the trademark search on "Derps" | LA-4 store listing |
| Week 1 | Create the free Supabase staging project in US West; add its access token, project ref and DB password as GitHub secrets | F-4 |
| Week 1 | Create the Expo account and EAS project; add the Expo token as a GitHub secret | F-5c |
| Week 2 | Create Sentry and PostHog accounts (US region); paste their public keys into EAS | F-6 |
| Week 3 | Google OAuth client for Android; paste into Supabase Auth settings | GS-2 |
| Week 3 | Stripe Identity sandbox; paste the secret key and webhook secret into Supabase function secrets | GS-6 |
| Week 9 | Free static host for the portal (for example Cloudflare Pages) | TS-B onward |
| Week 11 | Supabase Pro production project in US West; GitHub `production` environment with Brad as required reviewer | LA-3 |
| Week 12 | Privacy policy and terms text (Claude drafts, Brad or a lawyer approves) | LA-4 |
| Week 13 | Invite at least 12 Ventura owners to the closed beta | LA-5 |

## Risks and early warnings

| Risk | Early warning | Fallback |
| --- | --- | --- |
| D-U-N-S or Play business account takes longer than 2 weeks | No account by end of week 2 | EAS install link for Brad; Play track by week 6 at the latest |
| A location leak slips in | Privacy guard red | Guard is a required check; nothing merges |
| Deck is thin in the beta | `deck_empty` events | Honest empty state, Pack-first home, invite prompt (no fake pets) |
| Stripe Identity rejects some real IDs | `verification_result = failed` above 20% | `needs_review` path to senior moderator |
| Milestones slip | `status.md` weekly summary shows a milestone exit check missed by more than 3 days | Cut stretch items first (S-43 map, post-walk recap), never safety items |
| Expo SDK upgrade mid-build | SDK 59 goes stable during M2–M4 | Upgrade in its own task between milestones, not inside a story |
