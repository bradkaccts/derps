---
name: new-screen
description: Build a Derps app screen exactly to its approved mockup and UX spec entry, with all states, accessibility and tests. Use for any work under apps/mobile/app.
---

# New Derps screen

1. Find the screen ID (S-xx) in `docs/spec/02-ux-spec.md`, its mockup in `docs/design/mockups/`, and its
   route and guard in `docs/spec/06-technical-spec.md` §9.
2. List every element, state and string on the mockup. Each string must exist in
   `packages/shared/src/copy/en.ts` under the screen's key (`s22.*`). Add any missing ones that are in the
   mockup. A string not in the mockup is a visible difference: it waits for Brad.
3. Write failing tests first in `apps/mobile/app/**/__tests__/`: one per Given / When / Then, plus loading,
   empty, error and offline states, plus an accessibility test (labels, roles, 48 dp targets, 200% text).
4. Build with kit components from `apps/mobile/src/ui/` only. Data through typed hooks in
   `apps/mobile/src/api/` with TanStack Query. If the kit lacks a component the mockup needs, add it to the
   kit with its own tests first.
5. Run `pnpm --filter mobile test` and `pnpm lint`.
6. Take Android screenshots (default text, 200% text, and one city theme) from the preview build or the
   emulator, and attach them to the PR.
7. Run the `ux-checker` agent. If it reports any visible difference from the mockup, the PR waits for Brad.
