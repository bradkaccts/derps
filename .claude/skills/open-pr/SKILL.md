---
name: open-pr
description: Finish a Derps task. Runs the checks and review agents, writes the plain-English PR and changelog entry, updates the status file, and merges or waits for Brad. Use at the end of every task.
---

# Open and land a Derps pull request

1. Run `pnpm typecheck && pnpm lint && pnpm test`, and `supabase db reset && supabase test db` if
   `supabase/` changed. Fix failures; re-run only what failed while fixing, then the full set once.
2. Run the `reviewer` agent, plus `security-reviewer`, `rls-tester` and `ux-checker` where
   `docs/plan/01-agentic-workflow.md` says. Fix every must-fix. List the rest in the technical notes.
3. Decide the bucket using CLAUDE.md "What waits for Brad". When unsure, it waits.
4. Write the PR from `.github/pull_request_template.md`:
   - **What changed, in plain English**: two to five sentences for Brad. No file names, no jargon. Say what
     he can try on his phone.
   - **Why**: the task ID and each acceptance criterion ticked or explained.
   - **How it was checked**: tests added; screenshots for screens.
   - **Risk and rollback**.
   - **Technical notes**: plan, review findings and fixes, anything a future developer needs.
5. Add the same plain-English summary to the top of `docs/changelog.md` with the date.
6. Update `docs/plan/status.md`: state, PR link; mark dependants `ready` if this was their last dependency.
7. Push the branch and open the PR.
8. If CI is green and the change does not wait for Brad: squash merge, set the task to `done`, delete the
   branch. If it waits: label `needs-brad`, set the task to `waiting on Brad`, and go back to `start-task`
   for something that doesn't depend on it.
