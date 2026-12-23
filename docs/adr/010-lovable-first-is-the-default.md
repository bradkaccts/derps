# ADR 010: Lovable first, then plumbing, is the default way Derps is built

Status: Accepted (December 23, 2026). Amends ADR 009, point 5.

## Context

ADR 009 had Claude Code build the backend while Brad designed the screens in Lovable. Brad wants a firmer
order, for v1 and for every feature after it: "Build the UI in Lovable, get comfortable with the
look/feel, do some iterative user tests, then move to the complex plumbing code work with Claude Code."

## Decision

For v1 and for every later feature that members can see:

1. **Design.** Brad builds or changes the screens in Lovable with sample data only.
2. **User test.** Brad runs rounds of user tests on the Lovable build with real owners and fixes what they
   trip on, in Lovable.
3. **Sign-off.** Brad posts that the Lovable screens are approved. This is the gate.
4. **Handoff.** Claude Code imports the approved screens (the full import for v1, named screens after
   that), following `docs/plan/03-lovable-handoff.md`.
5. **Plumbing.** Claude Code updates the spec if the tests changed anything, then builds the backend and
   wires the screens, without changing how they look.

Claude Code writes no app or backend code for a feature before its sign-off. It may help with the design
and test steps without code: test scripts, summaries of tester notes, spec updates that Brad asks for.

Exceptions, which don't need a Lovable round: work members can't see (security fixes, performance,
infrastructure, the staff portal) and fixes to bugs in already approved screens.

## Consequences

- The v1 timeline gets longer (launch about week 22 instead of about week 17), because the backend no
  longer runs during design and tests. In return, the expensive work starts only once the screens are
  proven with real users.
- Each later feature's plan starts with a design and test phase in Brad's Lovable project, then a
  named-screen handoff. After the v1 handoff the Lovable project is kept for design work only and is never
  synced into `derps`.
