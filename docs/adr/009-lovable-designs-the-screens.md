# ADR 009: Brad designs the app screens in Lovable; Claude Code builds the backend behind them

Status: Accepted (December 23, 2026). Point 5 amended by ADR 010: the backend waits for the sign-off.

## Context

Brad wants to shape the look and feel of the app hands-on before the backend is built. Lovable now builds
native iPhone and Android apps with Expo and React Native, the stack chosen in ADR 001, and keeps that
code in an `expo` folder of its project. Connecting a Lovable project to GitHub always creates a new
repository, with two-way sync on one branch. Lovable mobile projects use one backend for the whole
project (Lovable Cloud or a Supabase project).

## Decision

1. Brad designs every v1 app screen in a new Lovable project, with sample data only: no Lovable Cloud,
   no Supabase connection, no sign-in, no analytics or other vendor SDKs.
2. Brad's sign-off on the Lovable screens replaces the December 12 mockups as the visual source of truth.
   At handoff, screenshots of every screen and state are saved in `docs/design/lovable-baseline/`, and
   later screen work is compared against them and the UX spec.
3. Claude Code imports the Lovable `expo` folder into `apps/mobile` in `derps` at a tagged commit
   (handoff task H-1), checks it on arrival, and refactors it to our conventions (H-2, H-3). Supabase
   (ADR 002) stays the only backend.
4. After handoff the Lovable repository is frozen. Further design changes go through a new, smaller
   handoff of named screens, never through two-way sync into `derps`.
5. Claude Code builds the backend (database, security rules, server functions, portal) from the technical
   spec while Brad designs, so the two run in parallel.

## Consequences

- The app's screen tasks become "wire the approved screen to the backend" tasks, which are smaller.
- Expo SDK version, navigation and styling approach are whatever Lovable produced. H-1 records them; if
  they differ from Expo Router or the technical spec's tokens approach, H-1 adapts the spec or proposes an
  ADR rather than rewriting Brad's screens.
- The Trust and Safety portal is still built by Claude Code in `apps/portal`.
- Lovable's own build and store tools are used only for Brad's testing during design. Store builds come
  from EAS in `derps` (quality doc: releases).
