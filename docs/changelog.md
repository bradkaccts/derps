# Changelog

Newest first. Each entry is the plain-English summary from its pull request: what changed for
members or for the project, and why.

## Dec 23, 2026 — Lovable first, then plumbing, as the standard way of working

From now on, every part of Derps that members see starts in Lovable. Brad builds the screens with sample data, tries them with a few real Ventura owners, fixes what trips people up, and signs off. Only then does Claude Code build the behind-the-scenes plumbing and connect it to those screens. Claude Code no longer builds anything while the design is still changing. For the first version this means about six weeks of design and user tests first, with launch now around week 22.

## Dec 23, 2026 — Two small choices settled

Pet cards show distance as a range, like "1 to 3 miles away", never a closer guess, so nobody can work out where someone lives. Notification quiet hours run from 10 PM to 8 AM by default. The docs and the old deck mockup now agree on both.

## Dec 23, 2026 — Screens get designed in Lovable first

Brad will design every app screen himself in Lovable, using sample pets and Packs, so he can get the look and feel right before anything is wired up. Meanwhile Claude Code builds the behind-the-scenes parts: the database, privacy rules, sign-in, ID checks and matching. Once Brad approves the screens, Claude Code brings them into the Derps project, checks them, and connects them to the real data without changing how they look. Launch moves from about week 16 to about week 17, because the screens now come first.

## Dec 22, 2026 — Build plan and technical spec ready for review

Claude Code now has a detailed rulebook for the build: exactly which data the app stores and who can see it, how the app talks to the server, every screen's address, where every word on screen comes from, and which usage events we count. There is also a week-by-week plan that breaks the four-month build into about 50 small tasks, each with its tests, what it depends on and whether it needs Brad's sign-off. Claude Code gets reviewer helpers that check its own work for bugs, privacy and design differences before anything merges, plus safety rails that stop it touching the live app or secrets. Nothing gets built until Brad approves the plan.

## Dec 13, 2026 — Logo and mascot chosen

Brad picked the boop bubble (a paw print whose pad is a chat bubble) as the Derps logo and app icon. The cartoon mutt stays as the in-app mascot for welcome, empty, waiting and oops moments. The icon files and ten mutt illustrations are now in the design folder, ready for the app.

## Dec 12, 2026 — Mockups approved

Brad approved the key-screen mockups, so building the app's screens can begin. Every screen is built to match them; anything that looks or behaves differently comes back to Brad first.

## Dec 12, 2026 — The development spec is in the repo

We added the full plan for rebuilding Derps as a native Android app: what we're building and why,
how every screen should look and behave, how the backend keeps members' locations private, how each
change gets tested and released, and the ordered list of work. We also added the rulebook Claude
Code follows (`CLAUDE.md`), including which changes Brad reviews before they go in. No app code
changed yet. Screen work starts once Brad approves the mockups.
