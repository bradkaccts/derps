## What changed (plain English)

<!-- 2 to 5 sentences a non-developer can follow. No file names or jargon. -->

## Why

Story: <!-- e.g. PK-3 --> 

- [ ] Acceptance criterion 1
- [ ] Acceptance criterion 2

## How it was checked

<!-- Tests added. For screens: Android screenshots at default and largest font size. -->

## Does this wait for Brad?

- [ ] No: matches the approved mockup/UX spec and is not on the "waits for Brad" list in CLAUDE.md
- [ ] Yes: <!-- which rule, e.g. visible UX difference, loosened security rule, new vendor, production -->

## Risk and rollback

## Definition of Done

- [ ] Acceptance criteria pass, with tests where automatable
- [ ] All required CI checks green, including the privacy guard
- [ ] New tables/functions have security rules and tests for every role
- [ ] Matches mockup and UX spec; tokens and copy-deck strings only; loading/empty/error/offline states
- [ ] Accessibility checks pass
- [ ] Analytics carry no personal details
- [ ] `docs/changelog.md` updated
- [ ] ADR added for any new decision; spec docs updated for any changed behaviour
- [ ] Works in the preview build on Android

## Technical notes
