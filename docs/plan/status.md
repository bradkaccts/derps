# Build status

Claude Code updates this file in the same pull request as each task. States: `not ready`, `ready`, `in progress`, `waiting on Brad`, `blocked`, `done`. A task is `ready` when every dependency is `done` and the Definition of Ready in [01-agentic-workflow.md](01-agentic-workflow.md) holds.

**Build start:** waiting for Brad's sign-off on the Lovable screens after user tests (ADR 010). Until then every task stays `not ready`, and Claude Code writes no app or backend code.

**Lovable design and user tests (phases D and U):** Brad is designing the screens in Lovable, then testing them with Ventura owners. H-1 and the foundations start when he posts "The Lovable screens are approved".

## Summary

| Phase | Done | Total | Exit check met |
| --- | --- | --- | --- |
| D and U (Brad) | — | — | no |
| M0 | 0 | 8 | no |
| B | 0 | 20 | no |
| H | 0 | 5 | no |
| M1 | 0 | 7 | no |
| M2 | 0 | 5 | no |
| M3 | 0 | 5 | no |
| M4 | 0 | 7 | no |
| M5 | 0 | 7 | no |
| M6 | 0 | 6 | no |

## Tasks

| Task | Phase | Depends on | State | Branch | PR |
| --- | --- | --- | --- | --- | --- |
| F-1a | M0 | — | not ready | | |
| F-1b | M0 | F-1a | not ready | | |
| F-2 | M0 | F-1b | not ready | | |
| F-3a | M0 | F-2 | not ready | | |
| F-3b | M0 | F-3a | not ready | | |
| F-3c | M0 | F-3b | not ready | | |
| F-3d | M0 | F-3b | not ready | | |
| F-4 | M0 | F-3d, Brad's staging project | not ready | | |
| GS-3-api | B | F-3d | not ready | | |
| GS-4-api | B | F-3d | not ready | | |
| GS-5-api | B | F-3d | not ready | | |
| GS-6-api | B | F-4, Brad's Stripe sandbox | not ready | | |
| GS-7-api | B | F-4 | not ready | | |
| PK-1 | B | F-3d | not ready | | |
| PK-2-api | B | PK-1, GS-5-api | not ready | | |
| PK-3-api | B | PK-1 | not ready | | |
| PK-4-api | B | PK-3-api | not ready | | |
| PK-6-api | B | PK-3-api | not ready | | |
| TS-A-api | B | F-3c | not ready | | |
| H-1 | H | D-7 sign-off, F-2 | not ready | | |
| H-2 | H | H-1 | not ready | | |
| H-3 | H | H-2 | not ready | | |
| F-5c | H | H-1 | not ready | | |
| F-6 | H | H-3 | not ready | | |
| GS-1-ui | M1 | H-3, PK-2-api | not ready | | |
| GS-2 | M1 | H-3, F-4, Brad's Google OAuth client | not ready | | |
| GS-3-ui | M1 | GS-2, GS-3-api | not ready | | |
| GS-4-ui | M1 | GS-3-ui, GS-4-api | not ready | | |
| GS-5-ui | M1 | GS-3-ui, GS-5-api | not ready | | |
| GS-6-ui | M1 | GS-3-ui, GS-6-api | not ready | | |
| GS-7-ui | M1 | GS-4-ui, GS-7-api | not ready | | |
| PK-2-ui | M2 | GS-5-ui, PK-2-api | not ready | | |
| PK-3-ui | M2 | PK-2-ui, PK-3-api | not ready | | |
| PK-4-ui | M2 | PK-3-ui, PK-4-api, GS-6-ui | not ready | | |
| PK-5 | M2 | PK-3-ui, GS-4-api | not ready | | |
| PK-6-ui | M2 | PK-3-ui, PK-6-api, GS-6-ui | not ready | | |
| DD-A-api | B | GS-4-api | not ready | | |
| DD-B1 | B | PK-1, GS-5-api | not ready | | |
| DD-B2 | B | DD-B1 | not ready | | |
| DD-C-api | B | DD-B1 | not ready | | |
| DD-E-api | B | DD-C-api, PK-4-api | not ready | | |
| MT-1-api | B | DD-E-api | not ready | | |
| MT-2-api | B | MT-1-api | not ready | | |
| MT-3-api | B | MT-2-api | not ready | | |
| MT-4-api | B | MT-1-api, PK-6-api | not ready | | |
| DD-A-ui | M3 | GS-4-ui, DD-A-api | not ready | | |
| DD-B3 | M3 | DD-B2, DD-A-ui | not ready | | |
| DD-C-ui | M3 | DD-B3, DD-C-api | not ready | | |
| DD-D | M3 | DD-C-ui | not ready | | |
| DD-E-ui | M3 | DD-D, DD-E-api, PK-4-ui | not ready | | |
| MT-1-ui | M4 | DD-E-ui, MT-1-api | not ready | | |
| MT-2-ui | M4 | MT-1-ui, MT-2-api | not ready | | |
| MT-3-ui | M4 | MT-2-ui, MT-3-api | not ready | | |
| MT-4-ui | M4 | MT-1-ui, MT-4-api | not ready | | |
| MT-5 | M4 | MT-4-ui | not ready | | |
| MT-6 | M4 | H-3 | not ready | | |
| TS-A-ui | M4 | TS-A-api, DD-E-ui | not ready | | |
| TS-B | M5 | F-3c | not ready | | |
| TS-C | M5 | TS-B, TS-A-api | not ready | | |
| TS-D | M5 | TS-C | not ready | | |
| TS-E | M5 | TS-D | not ready | | |
| TS-F | M5 | TS-E, H-3 | not ready | | |
| TS-G | M5 | TS-E | not ready | | |
| TS-H | M5 | TS-E, PK-1 | not ready | | |
| LA-1 | M6 | M4 | not ready | | |
| LA-2 | M6 | F-6, M4 | not ready | | |
| LA-3 | M6 | LA-1, Brad's Pro project | not ready | | |
| LA-4 | M6 | LA-1, trademark search clear | not ready | | |
| LA-5 | M6 | LA-3, LA-4 | not ready | | |
| LA-6 | M6 | LA-5 exit | not ready | | |

## Questions for Brad

None open.

## Decisions from Brad

- Dec 23, 2026: the deck and pet profiles show distance bands only (for example "1 to 3 miles away"), never an estimate like "About 2 miles away".
- Dec 23, 2026: quiet hours default to 10 PM to 8 AM.

## Weekly notes

None yet.
