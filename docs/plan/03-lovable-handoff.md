# Lovable handoff

Status: draft, 2026-12-23. Decision in [ADR 009](../adr/009-lovable-designs-the-screens.md).

How Brad's Lovable screens get into `derps`, and what Claude Code checks before building on them.

## Before handoff (Brad, in Lovable)

- One new Lovable project with the mobile app added; sample data only; no Lovable Cloud, Supabase,
  sign-in, analytics or payments connected.
- Every v1 screen in the UX spec (S-01 to S-42; S-43 is a stretch goal) exists, with its empty, loading
  and error states shown using sample data or a toggle.
- The project is connected to GitHub, which creates its own repository (for example
  `bradkaccts/derps-lovable`). Claude Code needs read access to it: add it to the Claude GitHub app's
  repositories.
- Brad signs off in the project chat: "The Lovable screens are approved." That message is the gate for H-1.

## What the Lovable project hands over

The [Lovable starter pack](https://claude.ai/artifact/8QSKvG4napGyjocRXMchVA) asks Lovable to build to
these conventions, so the arrival checks should mostly pass:

- Expo Router, strict TypeScript, React Native `StyleSheet` (no styling library).
- One tokens file and one copy file.
- Screens get data only through typed async functions in one data folder (the seam H-3 swaps for the API).
- Demo controls (state toggles for empty, loading, error, offline) in one removable folder.
- A `HANDOFF.md` listing screens, routes and data functions, which H-1 uses for the inventory.
- Covers S-01 to S-42; S-43, adoption and the staff portal are out of scope.

Open questions for Brad found while writing the pack (H-1 can't close them on its own):

- The deck mockup says "About 2 miles away", but the requirements allow distance bands only. The prompts use
  bands.
- Quiet hours end at 8 AM in the UX spec and 7 AM in backlog MT-5. The prompts use 8 AM.

## H-1 Import and arrival check

Claude Code, on branch `h-1-import-lovable-screens`:

1. Record the Lovable repository's commit SHA and tag it `handoff-1` there (or note the SHA if tagging is
   not possible).
2. Copy the `expo` folder into `apps/mobile` (a plain copy with the SHA in the commit message; no git
   subtree, so the two repositories never sync).
3. Run the arrival checks below. Each failure is either fixed in H-1 (if it changes nothing Brad sees) or
   listed in the PR for Brad.
4. Capture baseline screenshots of every screen and state into `docs/design/lovable-baseline/` from an
   Android emulator at default and 200% text.
5. Write `docs/design/lovable-baseline/inventory.md`: each Lovable screen mapped to its UX spec screen
   ID and technical spec route, plus anything in Lovable that the UX spec lacks, or the reverse.

**Gate: waits for Brad.** He confirms the inventory and screenshots match what he approved.

### Arrival checks

| Check | Pass when | If it fails |
| --- | --- | --- |
| Backend | No Supabase client, Lovable Cloud calls, API keys or URLs anywhere in the import | Remove them; screens fall back to sample data |
| Secrets | gitleaks finds nothing | Remove; tell Brad to rotate anything real |
| Vendors | No analytics, crash, payment or ad SDKs | Remove; ADR 008 modules replace them later |
| Permissions | `app.json` asks only for camera, photos, location, notifications and calendar, matching the plan | Extra ones removed, or flagged for Brad |
| Stack | Expo SDK version, navigation library and styling approach recorded | Adapt the technical spec or propose an ADR; don't rewrite screens |
| Builds | `pnpm --filter mobile typecheck` and an EAS `development` build succeed | Fix type errors without visible change |
| Workspace | Runs as `apps/mobile` in the pnpm workspace with `packages/shared` importable | Fix config |
| Licences | Every dependency is MIT, Apache, BSD, ISC or OFL (fonts) | Replace or flag |
| Sample data | All sample data sits behind the typed functions in the data folder | Move it there (H-3 swaps it for the API) |
| Demo controls | Live in their one removable folder | Move them there; remove in H-3 |
| Scope | Dogs and cats only; adoption hidden | Hide behind the `adoption` flag |

## H-2 Tokens, kit and copy

Branch `h-2-tokens-kit-copy`. No visible change allowed; the `ux-checker` agent compares every screen with
the baseline.

- Pull every colour, font, size, radius and spacing value into `packages/shared/src/tokens.ts` (or the
  styling system's theme, if Lovable used one), with the city themes as overrides.
- Turn repeated pieces into kit components in `apps/mobile/src/ui/` with accessibility tests.
- Move every string into `packages/shared/src/copy/en.ts`, keyed by screen ID.
- Turn on the lint rules for raw colours, raw sizes and raw strings, and the contrast test.
- Fix accessibility gaps that don't change the look (labels, roles, touch targets). Contrast or layout
  fixes that change the look go to Brad.

## H-3 Data seam

Branch `h-3-data-seam`. No visible change.

- Replace direct sample-data imports with typed hooks in `apps/mobile/src/api/` (TanStack Query), backed
  by a mock that returns the same sample data. Each later wire-up task swaps one hook's mock for the real
  call.
- Add the route guards from the technical spec §9 as no-op stubs, ready for sign-in and verification.
- Add the offline banner and outbox seams from §15.

## After handoff

- The Lovable repository is frozen: Brad disconnects it from GitHub or stops editing it.
- If Brad wants to redesign a screen later, he does it in Lovable and names the screens. Claude Code runs
  a smaller handoff (H-n) that copies only those screens, re-captures their baseline screenshots, and
  keeps the wiring. Never two-way sync.
- Small visual tweaks can also be asked of Claude Code directly in `derps`; they still wait for Brad
  because they are visible differences.
