# Derps v1 quality and delivery

Dec 13, 2026 · @Brad Kerr

## Summary

This doc sets how Claude Code proves each change works and how changes reach Brad's phone and then the Play Store. The aim is a build process that runs mostly unattended, stops itself when something breaks, and only asks Brad when a decision is his.

**How it works in five lines**

1. Every change is a pull request. Nothing goes straight to `main`.
2. Automated checks run on every pull request: types, lint, unit tests, database security tests, a privacy guard and an Android build. A red check blocks the merge.
3. Claude Code merges its own pull requests when checks pass, except for the kinds listed under Review rules, which wait for Brad.
4. Every merge to `main` updates staging and sends a fresh preview build to Brad's Android phone.
5. Production releases are batched, go through the Play Store's closed test track first, and need Brad's yes.

Testing only the risky parts deeply keeps the suite fast. The matching engine, the security rules and location privacy get the most tests, because a bug there hurts members. Pure layout gets the fewest, because Brad sees it on his phone every day.

## Testing strategy

Five layers, each with one job. A bug should be caught at the cheapest layer that can see it.

| Layer | Tool | What it proves | Where it runs |
| --- | --- | --- | --- |
| Engine unit tests | Vitest | Scoring, ranking, compatibility and safety rules give the right answer. The 77 existing tests move with the engine | Every pull request |
| Database tests | pgTAP via `supabase test db` | Every security rule: who can read and write each table, the verification gate, blocks, staff roles, no coordinates ever readable | Every pull request, against a local Supabase |
| Server function tests | Deno test | Deck, verification webhook (signature checks), notify, moderation, delete-account and export | Every pull request |
| App component tests | Jest + React Native Testing Library | Screens show the right state for loading, empty, error and success; forms validate; copy comes from the copy deck | Every pull request |
| End-to-end flows | Maestro on an Android emulator | The four core flows from the UX spec work on a real build: sign up to first Pack, swipe to match, match to meetup, report and block | Nightly on `main`, and before every release |

**Rules Claude Code follows**

- Every new table ships with database tests for each role (signed out, member, other member, blocked member, each staff role). A table without them fails CI.
- Every bug fix starts with a failing test that shows the bug.
- The engine keeps at least 90% line coverage. Other packages have no coverage target; tests follow risk, not a number.
- Tests never call real vendors. Stripe Identity, Expo push and OpenStreetMap are faked at the module boundary, and Stripe's sandbox is used only in the manual verification check.
- Seed data (`supabase/seed.sql`) gives every environment the same cast: ten Ventura County pets across neighborhoods, two Packs, one pending match, one staff account per role. Tests and Brad's demos use the same names.
- A flaky test is fixed or deleted the same day, never retried until green or skipped.

**Privacy guard**

Two checks run on every pull request and cannot be turned off without Brad's approval:

1. A database test signs in as an ordinary member and tries every table, view and function for a latitude, longitude or geography value. Any hit fails.
2. An API test calls the deck and profile endpoints with seed data and scans every response for coordinate-shaped fields or numbers. Any hit fails.

**Accessibility and design checks**

- Component tests assert every tappable element has an accessibility label and a 48 by 48 touch target.
- A contrast test reads the design tokens and fails if any text and background pair in use falls below WCAG AA.
- Each screen pull request includes Android screenshots at default and largest font size, so Brad can review without installing anything.

## Continuous integration

GitHub Actions runs the checks. The repo has no CI today, so setting this up is the first build story, before any feature work.

| Check | Runs on | Blocks merge | Target time |
| --- | --- | --- | --- |
| Type check (`tsc`) across all packages | Every pull request | Yes | 1 min |
| Lint and format (ESLint, Prettier) | Every pull request | Yes | 1 min |
| Engine and app unit tests | Every pull request | Yes | 2 min |
| Database: start local Supabase, apply all migrations from empty, run pgTAP | Every pull request | Yes | 4 min |
| Database types are current (generated types match the schema) | Every pull request | Yes | 1 min |
| Server function tests | Every pull request | Yes | 2 min |
| Privacy guard | Every pull request | Yes | Part of the above |
| Secret scan (gitleaks) | Every pull request | Yes | 30 s |
| Dependency audit (high and critical only) | Every pull request | Yes | 30 s |
| Android preview build, plus an iOS simulator build so iOS never quietly breaks (REL-2; needs no Apple account) | Pull requests that touch `apps/mobile` | No, but posts a QR code to install | 10 to 15 min |
| Maestro end-to-end flows | Nightly on `main`; release branches | Blocks release, not merge | 15 min |

The whole required set should finish in under 10 minutes. If it creeps past 15, Claude Code splits or caches jobs before adding features.

`main` is protected: pull request required, all required checks green, branch up to date, no force pushes. The `.env` file is removed from the repo and git-ignored in the same first story, replaced by `.env.example`.

## Branches, pull requests and review rules

**Branches.** One short-lived branch per backlog story, named after its ID (for example `pck-3-join-pack`). Merged with squash, so `main` reads as one line per story. Branches older than a week get split or closed.

**Every pull request has the same shape:**

1. **What changed, in plain English.** Two to five sentences a non-developer can follow. No file names or jargon in this part.
2. **Why.** The backlog story ID and its acceptance criteria, each ticked or explained.
3. **How it was checked.** Tests added, and for screens, Android screenshots (default and largest font).
4. **Risk and rollback.** What could go wrong and how to undo it.
5. **Technical notes.** Anything a future developer needs; this is where the jargon goes.

The plain-English part also goes into `docs/changelog.md`, so Brad can read the whole history of the build in one place.

**Who approves what**

| Kind of change | Who merges | Brad's part |
| --- | --- | --- |
| Code, tests, refactors, dependency updates, docs, CI | Claude Code, once checks pass | Reads the changelog when he likes |
| A screen built to an approved mockup and the UX spec, with no visible differences | Claude Code, once checks pass | Sees it in the next preview build |
| A visible UX difference from the approved mockup or UX spec: new screen, changed flow, changed copy meaning, new notification, changed celebration | Waits | Reviews screenshots and approves in the pull request |
| A change to security rules that loosens access, or to the privacy guard | Waits | Approves |
| A new vendor, paid service or permission request on the phone | Waits | Approves |
| A production database migration or production release | Waits | Approves the release pull request |

When Claude Code is unsure which row applies, it treats the change as one that waits. Small copy fixes such as typos follow the copy deck and don't wait.

**Code review without a second developer.** Before a pull request is marked ready, Claude Code runs a separate review pass over the diff (correctness, security rules, the CLAUDE.md conventions) and fixes what it finds. Security-sensitive pull requests also get a security review pass. Findings and fixes are noted in the technical notes.

## Releases

**From merge to Brad's phone**

| Step | What happens | Automatic? |
| --- | --- | --- |
| Merge to `main` | Staging database gets the new migrations; server functions deploy to staging | Yes |
| Preview update | JavaScript-only changes reach Brad's installed preview app over the air (EAS Update, `preview` channel) within minutes | Yes |
| Preview build | When native code or permissions change, a new Android build is made and installed through the Play internal testing track | Yes |
| Release candidate | Claude Code cuts a release branch, runs the Maestro flows, writes plain-English release notes and opens a release pull request | Yes, Brad is asked to review |
| Closed test | The build goes to the closed testing track for the Ventura beta group (12+ owners) | After Brad approves |
| Production | The Play Store production track, staged rollout at 10%, then 50%, then 100% over about 3 days if crash-free rate holds | Brad approves the start; each step is automatic if health holds |

**Versions.** The app uses one version number for each Play Store release (1.0.0, 1.1.0 and so on). Over-the-air updates are tied to the native build they were made for, so an update can never land on a build it would crash.

**Database migrations in production** run only from the release pull request, after a backup is confirmed, and always before the app that needs them ships. Every migration must work with the previous app version too, because some members won't update right away. Columns are added first and removed a release later.

**Rollback**

- Over-the-air update went wrong: republish the previous update to the channel. Takes minutes.
- Store build went wrong: halt the staged rollout in Play Console and ship a fix; members not yet updated never get it.
- Migration went wrong: a new forward migration that reverses it, because Supabase migrations don't run backward. For data loss, restore from the daily backup that Supabase Pro keeps for 7 days.

**Cadence.** Preview updates as often as stories merge. A production release about every two weeks during the beta, then as needed. A fix for a safety or privacy bug ships the same day, by over-the-air update if possible.

## Monitoring and incident response

**What's watched**

| Signal | Tool | Alert when | Goes to |
| --- | --- | --- | --- |
| App crashes and errors | Sentry | Crash-free sessions below 99.5%, or a new error affecting 5+ members | Brad by push, plus a GitHub issue |
| Server function errors | Supabase logs, forwarded to Sentry | Error rate above 2% for 10 minutes | Brad and a GitHub issue |
| Database health | Supabase dashboard and advisors | Security or performance advisor warning | GitHub issue, weekly |
| Safety reports | Staff portal | Any high-severity report (threat, minor, animal harm) | Brad by push immediately (TSP-7) |
| Product health | PostHog | Weekly summary of the success metrics in the requirements doc | Brad, weekly |

Brad can open Sentry, PostHog and the Supabase dashboard directly and read raw events and logs himself. None of them is required to understand the alerts, which are written in plain English.

**Severity levels**

| Level | Example | Response |
| --- | --- | --- |
| 1, critical | Location or ID data exposed; members can't sign in; app crashes on launch | Claude Code stops other work, ships a fix or turns the feature off, tells Brad right away. A short write-up follows within a day |
| 2, major | Matches or chat broken for some members; push not sending | Fixed within a day |
| 3, minor | Visual glitch, wrong copy, slow screen | Goes into the backlog |

**Kill switches.** Packs, Derpdates, Pack Walks, photo upload and push can each be turned off from a `feature_flags` table without a new build. A level 1 issue in one feature turns that feature off first, then gets fixed.

**Privacy incident rule.** If member location, ID results or contact details may have been exposed, Claude Code tells Brad immediately, stops the exposure, and keeps the evidence. Brad decides on notifying members; California law may require it.

## Definition of Done

A backlog story is done only when every line below is true. Claude Code ticks this list in each pull request.

- [ ] Every acceptance criterion in the story passes, each with a test where it can be automated.
- [ ] All required CI checks are green, including the privacy guard.
- [ ] New tables or functions have security rules and database tests for every role.
- [ ] Screens match the approved mockup and UX spec, use only design tokens and copy deck strings, and handle loading, empty, error and offline states.
- [ ] Screens pass the accessibility checks: labels, 48 by 48 touch targets, AA contrast, largest font size without clipping, reduced motion respected.
- [ ] Analytics events in the story are sent with no personal details beyond the anonymous member ID.
- [ ] The pull request has the plain-English summary, and `docs/changelog.md` is updated.
- [ ] Any new decision has an ADR in `docs/adr/`; any changed behaviour is reflected in the spec docs in `docs/spec/`.
- [ ] It works in the preview build on a real Android phone (Brad's or the emulator for non-visual stories).
- [ ] If the change waits for Brad under the review rules, he has approved it.

**Done for a release** adds: Maestro flows pass on the release build, release notes are written in plain English, the staging database has run the same migrations, and Brad has approved the release pull request.
