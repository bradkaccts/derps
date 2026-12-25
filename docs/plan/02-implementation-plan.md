# Derps v1 implementation plan

Status: draft for Brad's review, revised 2026-12-23 ([ADR 009](../adr/009-lovable-designs-the-screens.md),
[ADR 010](../adr/010-lovable-first-is-the-default.md)). Week 1 is the week Brad starts designing in Lovable.

**How Derps gets built (the default model).** Brad builds the screens in Lovable with sample data, gets
comfortable with the look and feel, and runs a few rounds of user tests on that build. Only when he signs
off does Claude Code start the plumbing: it imports the approved screens ([handoff](03-lovable-handoff.md)),
builds the backend from the technical spec, and wires the two together. Claude Code writes no code for the
app before the sign-off. Each backlog story with a screen is split into an **-api** task (database,
security rules, server functions, tests) and a **-ui** task (wire the approved screen to the API). Launch
is about week 22: the screens and user tests come first, and the backend no longer runs alongside them.

Every task below is one branch and one pull request, worked with the loop in
[01-agentic-workflow.md](01-agentic-workflow.md). Story IDs match [the backlog](../spec/05-backlog.md),
whose Given / When / Then criteria are the acceptance tests: -api tasks prove the server half, -ui tasks
the screen half. Schema, API, routes, copy keys and events come from the
[technical spec](../spec/06-technical-spec.md) (cited as TS §n).

Live progress lives in [status.md](status.md), not here.

## Phases at a glance

| Phase | Weeks | Who | Goal | Exit check |
| --- | --- | --- | --- | --- |
| D Design in Lovable | 1–4 | Brad | Every v1 screen and state, sample data only | Every flow works on Brad's phone in Lovable |
| U User tests | 5–6 | Brad, Claude helps with scripts and summaries | 2 or 3 rounds with Ventura owners on the Lovable build, fixing what they trip on | Brad posts "The Lovable screens are approved" |
| H Handoff and M0 Foundations | 7–9 | Claude Code, Brad checks the baseline | Repo, CI, Lovable screens imported, tokens, kit, copy, data seam, database baseline, staging, test builds | Brad confirms the baseline; Derps test build on his phone; privacy guard green |
| M1 Get started | 9–11 | Claude Code | Sign-in, pets, home area, verification: backend and wiring | Brad signs up, adds pets and gets verified on staging |
| M2 Packs | 11–13 | Claude Code | Packs home, join, chat, photos, walks: backend and wiring | Brad joins a Pack and RSVPs to a walk |
| M3 Derpdates and chat | 13–15 | Claude Code | Quiz, deck, match, chat: backend and wiring | Two test accounts match and chat |
| M4 Meetups and push | 15–17 | Claude Code | Propose, remind, check in, feedback, push | A match becomes a checked-in meetup with push all the way |
| M5 Safety portal | 11–17, parallel | Claude Code | Reports, actions, appeals, audit | Brad handles a report end to end |
| M6 Beta and launch | 18–21 | Claude Code, Brad approves | Hardening, production, listing, beta | Live on Google Play, about week 22 |

```mermaid
gantt
  dateFormat  X
  axisFormat  W%s
  section Brad in Lovable
  D Design                 :d, 1, 4w
  U User tests             :u, 5, 2w
  section Claude Code
  H Handoff and M0         :h, 7, 3w
  M1 Get started           :m1, 9, 3w
  M2 Packs                 :m2, 11, 3w
  M3 Derpdates and chat    :m3, 13, 3w
  M4 Meetups and push      :m4, 15, 3w
  M6 Beta and launch       :m6, 18, 4w
  section Portal
  M5 Safety portal         :m5, 11, 7w
```

Milestones M1 to M4 overlap by a week: the backend lane starts the next milestone's -api tasks while the
app lane finishes the current wire-up.

**The date that matters most is Brad's sign-off after the user tests,** planned for the end of week 6.
Nothing in Claude Code's part starts before it, so each week it moves, launch moves by a week.

## Lanes

One session per lane at a time, so two sessions never edit the same migration or screen.

- **DB**: migrations, security rules, database functions, pgTAP.
- **FN**: edge functions and integrations.
- **APP**: the imported Expo app, kit and wire-up (from H onward).
- **OPS**: CI, environments, builds.
- **PORTAL**: Trust and Safety portal.

Gate: **auto** = Claude Code merges when green. **Brad** = waits for Brad in the PR, with the reason.
Size: S under a day, M one to two days, L three days or more.

## D Design in Lovable (weeks 1–4, Brad)

Not Claude Code tasks; listed so the plan shows what the handoff expects. The Lovable starter pack has a
ready-to-paste prompt for each.

| Step | Screens | Done when |
| --- | --- | --- |
| D-1 | App shell: four tabs, fonts, colours, city themes, logo, mascot | Tabs look right on Brad's phone (Lovable "Try on Android") |
| D-2 | Onboarding: S-01 to S-06 | Every screen and the verify gate shown |
| D-3 | Packs: S-10 to S-15 | Including empty Pack, full walk |
| D-4 | Derpdates: S-20 to S-25 | Including empty deck and the match moment |
| D-5 | Messages and meetups: S-30 to S-33 | Including blurred contact details |
| D-6 | Me, settings, Safety Center: S-40 to S-42 | Including delete account |
| D-7 | All states | Loading, empty, error and offline shown for each screen, ready for testers |

Rules for the Lovable project: sample data only; no Lovable Cloud, Supabase, sign-in, analytics or
payments; dogs and cats only; connect GitHub at the end so Claude Code can read it.

## U User tests on the Lovable build (weeks 5–6, Brad)

The Lovable build is clickable on a phone with sample data, so it can be tested with real owners before
any plumbing exists. Changes found here are cheap; the same change after wiring costs days.

| Step | What | Who |
| --- | --- | --- |
| U-1 | Recruit 5 to 8 Ventura dog and cat owners, a mix of the PRD personas | Brad |
| U-2 | Test script: 5 tasks (sign up and add a pet, find and join a Pack, plan a walk, match and say hi, propose a meetup), with what to watch for | Claude drafts, Brad approves |
| U-3 | Round 1: each tester uses the Lovable build on their phone for 20 to 30 minutes while Brad watches | Brad |
| U-4 | Summary: where people got stuck, what they said, suggested fixes ranked by how many tripped on it | Claude, from Brad's notes |
| U-5 | Fix in Lovable, then round 2 (and round 3 if a fix was big) | Brad |
| U-6 | Sign-off: Brad posts "The Lovable screens are approved" | Brad |

Testers see sample pets only and are told so. No tester data is collected in the Lovable build.


## M0 Foundations (weeks 7–9, after sign-off)

F-1a, F-1b and F-2 come first in week 7, so H-1 has a workspace and CI to land in.

| Task | What | Depends on | Lane | Size | Spec | Tests first | Gate |
| --- | --- | --- | --- | --- | --- | --- | --- |
| F-1a | Push the old Lovable web app to `legacy/lovable-web`; pnpm workspace with `apps/portal`, `packages/engine`, `packages/shared`, an empty `apps/mobile` placeholder; move engine from `src/lib/playdates` | — | OPS | M | ADR 003 | Existing 77 engine tests run from the new package unchanged | auto |
| F-1b | Remove `.env`, add `.env.example`, git-ignore env files, gitleaks config | F-1a | OPS | S | TS §13 | Secret scan finds nothing | auto |
| F-2 | GitHub Actions: typecheck, lint, unit, pgTAP, secret scan, dependency audit; branch protection on `main` | F-1b | OPS | M | Quality doc: CI | A PR with a failing test is blocked; under 10 min | auto |
| F-3a | Baseline migration 1: enums, helpers, reworked kept tables, `public_profiles`, `private` schema | F-2 | DB | L | TS §1–2, ADR 004, 007 | pgTAP: tables, columns, helpers | auto |
| F-3b | Baseline migration 2: new tables, RLS, Storage buckets, append-only audit log | F-3a | DB | L | TS §2, §3, §16 | RLS on everywhere; audit log rejects update and delete | auto |
| F-3c | RLS matrix suite for all 8 identities, privacy guard, "every table has a test" meta-test | F-3b | DB | L | TS §3 | This task is the tests | **Brad**: creates the privacy guard tests |
| F-3d | `seed.sql`, `testIds.ts`; remove `drizzle/` | F-3b | DB | M | TS §14 | Seed counts match TS §14 | auto |
| F-4 | Staging deploy on merge (migrations, functions, seed) | F-3d, Brad's staging project | OPS | S | Arch: environments | First real deploy succeeds | auto |

## Backend for M1 and M2 (weeks 9–12, DB and FN lanes)

All server-side, tested with pgTAP and Deno tests against the seed. Each -api task lands before its -ui partner.

| Task | What | Depends on | Lane | Size | Spec | Gate |
| --- | --- | --- | --- | --- | --- | --- |
| GS-3-api | `accept_terms()` | F-3d | DB | S | TS §4 | auto |
| GS-4-api | Pet rules, `pet-photos` bucket policies, `strip-exif` function | F-3d | DB + FN | M | TS §2, §5, §16 | auto; security review |
| GS-5-api | `set_home_area()` with ~500 m snapping, region and theme lookup | F-3d | DB | M | TS §4, Arch: location privacy | auto; security review |
| GS-6-api | `verification-session`, `verification-webhook` (Stripe Identity sandbox) | F-4, Brad's Stripe sandbox | FN | L | TS §5, ADR 006 | auto; security review |
| GS-7-api | `delete-account`, `export-data`, purge job | F-4 | FN | M | TS §5, §17 | auto; security review |
| PK-1 | Regions, neighbourhoods, founding Packs, admin functions | F-3d | DB | M | TS §2, §4 | auto |
| PK-2-api | `suggested_packs()` ranking, signed-out variant | PK-1, GS-5-api | DB | M | TS §4 | auto |
| PK-3-api | `join_pack()`, `leave_pack()`, rate limit | PK-1 | DB | S | TS §4, §7 | auto |
| PK-4-api | Pack messages, Realtime publication, `message-safety` trigger | PK-3-api | DB | M | TS §2, §3 | auto; security review |
| PK-6-api | Pack Walks, `rsvp_walk()`, `check_in_walk()`, reminders job | PK-3-api | DB | M | TS §4, §17 | auto |
| TS-A-api | `report_content()`, `block_member()`, severity, urgent alert | F-3c | DB | M | TS §4 | auto; security review |

## H Handoff (weeks 7–9)

Runbook: [03-lovable-handoff.md](03-lovable-handoff.md).

| Task | What | Depends on | Lane | Size | Gate |
| --- | --- | --- | --- | --- | --- |
| H-1 | Import Lovable's `expo` folder into `apps/mobile`, arrival checks, baseline screenshots, screen inventory | U-6 sign-off, F-2 | APP | M | **Brad**: confirms the baseline matches what he approved |
| H-2 | Tokens, kit components, copy deck and lint rules pulled from the imported screens, no visible change | H-1 | APP | L | auto (ux-checker finds no difference) |
| H-3 | Data seam: typed API hooks backed by sample-data mocks, route guard stubs, offline banner and outbox seams | H-2 | APP | M | auto |
| F-5c | EAS profiles; preview builds to the Play internal testing track (or an install link until the Play account is ready); OTA `preview` channel | H-1 | OPS | M | auto |
| F-6 | Sentry and PostHog behind `errors` and `analytics` modules; `useFlag()`; event catalog test | H-3 | APP | M | **Brad**: new vendors (already chosen in ADR 008) |

## M1 Get started wire-up (weeks 10–11)

| Task | What | Depends on | Lane | Size | Gate |
| --- | --- | --- | --- | --- | --- |
| GS-1-ui | S-01 Welcome and signed-out Pack browsing on real data | H-3, PK-2-api | APP | S | auto |
| GS-2 | S-03 Google and email-code sign-in, secure session storage | H-3, F-4, Brad's Google OAuth client | APP | M | auto; security review |
| GS-3-ui | S-04 age and terms gate | GS-2, GS-3-api | APP | S | auto |
| GS-4-ui | S-05 add a pet, camera first, EXIF strip before upload | GS-3-ui, GS-4-api | APP | M | **Brad**: camera and photo permission |
| GS-5-ui | S-02 home area, city theme switch | GS-3-ui, GS-5-api | APP | S | **Brad**: location permission |
| GS-6-ui | S-06 verify with the Stripe Identity SDK | GS-3-ui, GS-6-api | APP | M | **Brad**: vendor SDK and camera use |
| GS-7-ui | S-40 Me, S-41 settings shell, delete and export | GS-4-ui, GS-7-api | APP | S | auto |

## M2 Packs wire-up (weeks 12–13)

| Task | What | Depends on | Lane | Size | Gate |
| --- | --- | --- | --- | --- | --- |
| PK-2-ui | S-10 Packs home | GS-5-ui, PK-2-api | APP | S | auto |
| PK-3-ui | S-11 Find Packs, S-12 detail, join and leave | PK-2-ui, PK-3-api | APP | S | auto |
| PK-4-ui | S-13 Pack chat with Realtime and the outbox | PK-3-ui, PK-4-api, GS-6-ui | APP | M | auto |
| PK-5 | Pack photo wall: bucket policies and S-12 wall | PK-3-ui, GS-4-api | DB + APP | M | auto |
| PK-6-ui | S-14 walk detail, S-15 plan a walk, RSVP, check-in | PK-3-ui, PK-6-api, GS-6-ui | APP | M | auto |

## Backend for M3 and M4 (weeks 12–15, DB and FN lanes)

| Task | What | Depends on | Lane | Size | Gate |
| --- | --- | --- | --- | --- | --- |
| DD-A-api | Quiz results and Vibe Card stored per pet (engine `quiz.ts`, `vibe-card.ts`) | GS-4-api | DB | S | auto |
| DD-B1 | `find_candidates()`: PostGIS, both-way filters, blocks, swipe history | PK-1, GS-5-api | DB | L | auto; security review |
| DD-B2 | `deck` edge function: engine scoring, reasons, distance bands, privacy response scan | DD-B1 | FN | M | **Brad**: adds a privacy guard test |
| DD-C-api | `swipe()`, `undo_swipe()`, Boop limit, match trigger | DD-B1 | DB | M | auto |
| DD-E-api | Match messages, contact blur and share, `unmatch()`, expiry job | DD-C-api, PK-4-api | DB | M | auto; security review |
| MT-1-api | `propose_meetup()`, `respond_meetup()`, `cancel_meetup()` | DD-E-api | DB | M | auto |
| MT-2-api | `check_in_meetup()`, reminders and completion jobs | MT-1-api | DB | S | auto |
| MT-3-api | `submit_feedback()`, trust score, Pals | MT-2-api | DB | M | auto; security review |
| MT-4-api | Push tokens, `notify` function, database webhooks, quiet hours | MT-1-api, PK-6-api | FN | L | auto |

## M3 Derpdates and chat wire-up (weeks 14–15)

| Task | What | Depends on | Lane | Size | Gate |
| --- | --- | --- | --- | --- | --- |
| DD-A-ui | S-20 quiz, S-21 Vibe Card | GS-4-ui, DD-A-api | APP | S | auto |
| DD-B3 | S-22 deck, S-23 pet profile, S-25 filters, honest empty states | DD-B2, DD-A-ui | APP | M | auto |
| DD-C-ui | Swipe, Boop, undo with the offline queue | DD-B3, DD-C-api | APP | M | auto |
| DD-D | S-24 match moment with falling treats | DD-C-ui | APP | S | auto |
| DD-E-ui | S-30 inbox, S-31 match chat, photos, share contact, unmatch | DD-D, DD-E-api, PK-4-ui | APP | M | auto |

## M4 Meetups and push wire-up (weeks 16–17)

| Task | What | Depends on | Lane | Size | Gate |
| --- | --- | --- | --- | --- | --- |
| MT-1-ui | S-32 propose, accept, decline, counter | DD-E-ui, MT-1-api | APP | S | auto |
| MT-2-ui | S-33 meetup card, add to calendar, check-in | MT-1-ui, MT-2-api | APP | M | **Brad**: calendar permission |
| MT-3-ui | Private feedback prompt | MT-2-ui, MT-3-api | APP | S | auto |
| MT-4-ui | Push registration, deep links, notification permission prompt | MT-1-ui, MT-4-api | APP | M | **Brad**: notification permission and new notifications |
| MT-5 | S-41 notification settings and quiet hours | MT-4-ui | APP | S | auto |
| MT-6 | S-42 Safety Center | H-3 | APP | S | auto |
| TS-A-ui | Report and block sheets from profile, pet, messages, Pack posts, meetups | TS-A-api, DD-E-ui | APP | M | auto |

## M5 Trust and Safety portal (weeks 11–17, parallel)

Claude Code builds the portal itself; it isn't designed in Lovable. Its screens follow the portal section
of the UX spec (P-01 to P-07).

| Task | What | Depends on | Lane | Size | Gate |
| --- | --- | --- | --- | --- | --- |
| TS-B | Portal shell (Vite, React, shadcn/ui), staff sign-in with two-factor, role routing | F-3c | PORTAL | M | auto; security review |
| TS-C | P-02 report queue, P-03 report detail | TS-B, TS-A-api | PORTAL | M | auto |
| TS-D | P-04 member view, audited ID-record view | TS-C | DB + PORTAL | M | auto; security review |
| TS-E | P-05 actions with `moderate()`, restrictions and audit in one transaction | TS-D | DB + PORTAL | L | auto; security review |
| TS-F | P-06 appeals in the portal and the app | TS-E, H-3 | DB + PORTAL + APP | M | auto |
| TS-G | Audit log screen and export | TS-E | PORTAL | S | auto |
| TS-H | P-07 admin: staff roles, regions, founding Packs, flags, rate limits | TS-E, PK-1 | DB + PORTAL | M | auto; security review |

## M6 Beta and launch (weeks 18–21)

| Task | What | Depends on | Lane | Size | Gate |
| --- | --- | --- | --- | --- | --- |
| LA-1 | Quality pass: Maestro journeys for every exit check, 200% text and offline sweeps, cold start under 3 s | M4 | APP | L | auto |
| LA-2 | Success metrics dashboard in PostHog | F-6, M4 | OPS | S | auto |
| LA-3 | Production Supabase (Pro, US West), production EAS profile, first release PR | LA-1, Brad's Pro project | OPS | M | **Brad**: production migration and release |
| LA-4 | Play listing, screenshots, data safety form, privacy policy and terms pages | LA-1, trademark search clear | OPS | M | **Brad**: listing and policy text |
| LA-5 | Closed Ventura beta: founding Packs live, feedback form, daily crash and report review | LA-3, LA-4 | OPS | 2 weeks | **Brad**: closed track release |
| LA-6 | Launch: staged rollout 10% → 50% → 100% | LA-5 exit | OPS | S | **Brad**: production rollout |

iPhone follows about 4 weeks after Android is stable. Lovable's project already targets both platforms, and
CI keeps an iOS simulator build green from H-1 onward.

## Brad's to-dos

| Needed by | To-do | Unblocks |
| --- | --- | --- |
| Week 1 | Start a new Lovable project with the mobile app (sample data only) | D |
| Week 1 | Start the Google Play business account (D-U-N-S can take a few weeks) | F-5c Play track |
| Week 1 | Start the trademark search on "Derps" | LA-4 |
| Week 4 | Invite 5 to 8 Ventura owners to try the Lovable build | U |
| Week 6 | Create the free Supabase staging project in US West; add its token, ref and DB password as GitHub secrets | F-4 |
| End of week 6 | Connect the Lovable project to GitHub, give the Claude GitHub app read access, and post the sign-off | H-1, and everything after it |
| Week 7 | Expo account and EAS project; add the Expo token as a GitHub secret | F-5c |
| Week 8 | Sentry and PostHog accounts (US region); paste their public keys into EAS | F-6 |
| Week 8 | Stripe Identity sandbox; paste the secret key and webhook secret into Supabase function secrets | GS-6-api |
| Week 9 | Google OAuth client for Android; paste into Supabase Auth settings | GS-2 |
| Week 10 | Free static host for the portal (for example Cloudflare Pages) | TS-B onward |
| Week 17 | Supabase Pro production project in US West; GitHub `production` environment with Brad as required reviewer | LA-3 |
| Week 18 | Privacy policy and terms text (Claude drafts, Brad or a lawyer approves) | LA-4 |
| Week 19 | Invite at least 12 Ventura owners to the closed beta (user testers are a good start) | LA-5 |

## Risks and early warnings

| Risk | Early warning | Fallback |
| --- | --- | --- |
| Design or user tests take longer than planned | D-5 not started by week 3, or round 2 still finds blockers | Launch moves a week for each week of delay; Claude Code can draft test scripts and summaries to keep rounds short |
| User tests ask for something the spec doesn't cover | U-4 summary | Brad decides; the spec and backlog are updated before handoff, so the plumbing builds the right thing |
| Lovable code doesn't fit our stack (navigation, styling, SDK) | H-1 arrival check | Adapt the spec or write an ADR; never rewrite approved screens without Brad |
| Lovable screens and the backend disagree (a field, a state) | H-1 inventory, -ui task planning | Change the API if it's ours to change; otherwise ask Brad which wins |
| Two copies drift after handoff | Edits in the Lovable repo after H-1 | Lovable repo frozen; later redesigns come through a named-screen handoff |
| Play account takes longer than expected | No account by week 7 | Lovable "Try on Android" during design and tests, then an EAS install link |
| A location leak slips in | Privacy guard red | Required check; nothing merges |
| Thin deck in the beta | `deck_empty` events | Honest empty state, Packs first, invite prompt (no fake pets) |
| Stripe Identity rejects real IDs | Over 20% `failed` | `needs_review` path to senior moderator |
