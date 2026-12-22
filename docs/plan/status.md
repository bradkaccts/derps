# Build status

Claude Code updates this file in the same pull request as each task. States: `not ready`, `ready`, `in progress`, `waiting on Brad`, `blocked`, `done`. A task is `ready` when every dependency is `done` and the Definition of Ready in [01-agentic-workflow.md](01-agentic-workflow.md) holds.

**Build start:** waiting for Brad to approve the technical spec and this plan. Until then every task stays `not ready`.

## Summary

| Milestone | Done | Total | Exit check met |
| --- | --- | --- | --- |
| M0 | 0 | 12 | no |
| M1 | 0 | 7 | no |
| M2 | 0 | 6 | no |
| M3 | 0 | 7 | no |
| M4 | 0 | 6 | no |
| M5 | 0 | 8 | no |
| M6 | 0 | 6 | no |

## Tasks

| Task | Milestone | Depends on | State | Branch | PR |
| --- | --- | --- | --- | --- | --- |
| F-1a | M0 | — | not ready | | |
| F-1b | M0 | F-1a | not ready | | |
| F-2 | M0 | F-1b | not ready | | |
| F-3a | M0 | F-2 | not ready | | |
| F-3b | M0 | F-3a | not ready | | |
| F-3c | M0 | F-3b | not ready | | |
| F-3d | M0 | F-3b | not ready | | |
| F-4 | M0 | F-3d, Brad: staging project | not ready | | |
| F-5a | M0 | F-1a | not ready | | |
| F-5b | M0 | F-5a | not ready | | |
| F-5c | M0 | F-5a, F-2, Brad: Expo account | not ready | | |
| F-6 | M0 | F-5a, F-3b, Brad: Sentry and PostHog | not ready | | |
| GS-1 | M1 | F-5b, F-3d | not ready | | |
| GS-2 | M1 | F-4, F-5b, Brad: Google OAuth | not ready | | |
| GS-3 | M1 | GS-2 | not ready | | |
| GS-4 | M1 | GS-3 | not ready | | |
| GS-5 | M1 | GS-3 | not ready | | |
| GS-6 | M1 | GS-3, Brad: Stripe sandbox | not ready | | |
| GS-7 | M1 | GS-4 | not ready | | |
| PK-1 | M2 | F-3d | not ready | | |
| PK-2 | M2 | PK-1, GS-5 | not ready | | |
| PK-3 | M2 | PK-2 | not ready | | |
| PK-4 | M2 | PK-3, GS-6 | not ready | | |
| PK-5 | M2 | PK-3, GS-4 | not ready | | |
| PK-6 | M2 | PK-3, GS-6 | not ready | | |
| DD-A | M3 | GS-4 | not ready | | |
| DD-B1 | M3 | PK-1, GS-5 | not ready | | |
| DD-B2 | M3 | DD-B1 | not ready | | |
| DD-B3 | M3 | DD-B2, DD-A | not ready | | |
| DD-C | M3 | DD-B3 | not ready | | |
| DD-D | M3 | DD-C | not ready | | |
| DD-E | M3 | DD-D, PK-4 | not ready | | |
| MT-1 | M4 | DD-E | not ready | | |
| MT-2 | M4 | MT-1 | not ready | | |
| MT-3 | M4 | MT-2 | not ready | | |
| MT-4 | M4 | MT-1, PK-6 | not ready | | |
| MT-5 | M4 | MT-4 | not ready | | |
| MT-6 | M4 | F-5b | not ready | | |
| TS-A | M5 | GS-6 | not ready | | |
| TS-B | M5 | F-3c | not ready | | |
| TS-C | M5 | TS-B, TS-A | not ready | | |
| TS-D | M5 | TS-C | not ready | | |
| TS-E | M5 | TS-D | not ready | | |
| TS-F | M5 | TS-E | not ready | | |
| TS-G | M5 | TS-E | not ready | | |
| TS-H | M5 | TS-E, PK-1 | not ready | | |
| LA-1 | M6 | M4 done | not ready | | |
| LA-2 | M6 | F-6, M4 done | not ready | | |
| LA-3 | M6 | LA-1, Brad: Pro project | not ready | | |
| LA-4 | M6 | LA-1, Brad: trademark search | not ready | | |
| LA-5 | M6 | LA-3, LA-4 | not ready | | |
| LA-6 | M6 | LA-5 | not ready | | |

## Questions for Brad

None yet.

## Weekly notes

None yet.
