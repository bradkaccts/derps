---
name: start-task
description: Start a Derps build session. Picks the next ready task from the status file, checks it is ready, and writes the plan. Use at the beginning of every Claude Code session on Derps.
---

# Start a Derps task

1. Read `CLAUDE.md`, `docs/plan/01-agentic-workflow.md`, `docs/plan/status.md` and the top three entries of
   `docs/changelog.md`.
2. If `status.md` says the build has not started (waiting for Brad's approval), stop and say so.
3. Pick the first task in `status.md` whose state is `ready`, or whose state is `not ready` but every
   dependency is `done` and no Brad to-do is outstanding. If the user named a task, use that one instead,
   but only if its dependencies are done. Check no other open PR already works on it
   (`gh api repos/{owner}/{repo}/pulls?state=open`).
4. Read the task's row in `docs/plan/02-implementation-plan.md`, its backlog story in
   `docs/spec/05-backlog.md`, and every spec section it cites. For screens, also open the Lovable baseline screenshots.
5. Check the Definition of Ready. If something is missing, add a question under "Questions for Brad" in
   `status.md`, set the task to `blocked`, and go back to step 3.
6. Create the branch `<task-id-lowercase>-<slug>` from the latest `main`, for example `pk-3-join-pack`.
   Set the task to `in progress` with the branch name in `status.md`, and commit that as the first commit.
7. Write the plan: files to touch, tests to write (one per Given / When / Then), risks, and which review
   agents will run. If the plan exceeds about 400 changed lines, split the task into lettered sub-tasks in
   `status.md` and `02-implementation-plan.md` and do only the first.
8. Continue with the right skill: `new-migration`, `new-edge-function`, `new-screen`, then `open-pr`.
