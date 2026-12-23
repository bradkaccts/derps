# Derps v1 backlog

Dec 13, 2026 · @Brad Kerr

## Summary

> **Dec 23, 2026:** screens are now designed by Brad in Lovable and imported (ADR 009). The implementation plan splits each story with a screen into an -api task (server half of the criteria) and a -ui task (screen half). F-5a and F-5b are replaced by handoff tasks H-1 to H-3. The criteria below are unchanged.

This is the ordered list of work Claude Code builds from, one story per pull request. It turns the requirement IDs in the [product requirements](https://claude.ai/artifact/L3RrBrfFixMmkprTGiDPUS), the screens in the [UX spec](https://claude.ai/artifact/RAyPKDT1mJ44AmQM8Dy7J9) and the tables in the [architecture doc](https://claude.ai/artifact/UAUoALuvAH4LpQubYAGzuL) into buildable pieces with tests.

| Phase | Goal | Ends when | Rough size |
| --- | --- | --- | --- |
| 0. Foundations | Repo, CI, database baseline, design kit | A blank app with the Derps look installs on Brad's phone from CI | 1 to 2 weeks |
| 1. Get started | Sign-in, pets, home area, verification | Brad can sign up, add his pets and get verified on staging | 2 weeks |
| 2. Packs | Packs home, join, chat, photos, Pack Walks | Brad can join a Pack and RSVP to a walk | 2 to 3 weeks |
| 3. Derpdates and chat | Quiz, deck, match moment, match chat | Two test accounts can match and chat | 2 weeks |
| 4. Meetups and notifications | Propose, remind, check in, feedback, push | A match becomes a checked-in meetup with push all the way | 2 weeks |
| 5. Trust and Safety portal | Reports, actions, appeals, audit | Brad can handle a report end to end from the portal | 2 weeks, can overlap 3 and 4 |
| 6. Beta and launch | Hardening, store listing, closed beta | Live on Google Play in Ventura County | 3 to 4 weeks, including the beta |

Sizes assume Claude Code works most days with Brad reviewing within a day or two. The total is about 4 months to public launch.

**How stories are written.** Each story has an ID (phase area and number), the requirement it serves, the screens it touches, and acceptance criteria as Given / When / Then. Each criterion becomes a test where it can be automated. A story is done by the Definition of Done in the [quality and delivery doc](https://claude.ai/artifact/MyNTTadKmYtjmbXndpXbo9).

**Ordering rules.** Stories run in the order listed within a phase. Claude Code may reorder within a phase when a dependency makes it sensible, and notes why in the changelog. It never starts a phase before the previous one's end check passes, except Phase 5, which can start once Phase 1 is done. Stories marked 🎨 include screens. Their pull requests carry Android screenshots, and they wait for Brad only if the result differs from the approved mockup or UX spec.

**Gate before any of this:** Brad approves the mockups in the UX spec. Phase 0 stories with no visual output (repo, CI, database) can start before that; anything with a screen waits.

## Phase 0: Foundations

**F-1 Preserve the Lovable app and set up the workspace** · ADR 003

- Given the current repo, when F-1 merges, then the Lovable web app is on the `legacy/lovable-web` branch and `main` holds `apps/mobile`, `apps/portal`, `packages/engine`, `packages/shared`, `supabase/` and `docs/` as a pnpm workspace.
- Given the engine moves to `packages/engine`, when tests run, then all 77 existing engine tests pass unchanged.
- Given the repo, when anyone clones it, then `.env` is gone, `.env.example` lists every variable, and a secret scan finds nothing.

**F-2 Continuous integration** · REL-2, quality doc

- Given a pull request, when it opens, then type check, lint, unit tests, database tests, secret scan and dependency audit run, and a red check blocks merging.
- Given `main`, when someone tries to push directly or force-push, then GitHub refuses.
- Given the required checks, when they run on a typical pull request, then they finish in under 10 minutes.

**F-3 Database baseline with the privacy fixes** · ADR 004, 005, 007

- Given an empty database, when all migrations run, then every table in the architecture doc exists, with row-level security on and default-deny.
- Given a signed-in ordinary member, when they query any table, view or function, then no latitude, longitude or geography value comes back (privacy guard test).
- Given a signed-in member, when they read another member's profile, then they see first name, avatar and badge only, never a phone number.
- Given the Drizzle folder, when F-3 merges, then it is removed and Supabase CLI migrations are the only schema source.
- Given `seed.sql`, when it loads, then the shared cast of 10 Ventura County pets, 2 Packs, 1 pending match and one staff account per role exists.

**F-4 Staging environment** · architecture: environments

- Given Brad has created the free staging project in US West, when a pull request merges, then migrations and server functions deploy there automatically.
- Given staging, when Brad signs in with Google, then sign-in works and Storage buckets exist.

**F-5 Expo app shell and design kit** 🎨 · UX spec: principles, tokens

- Given the app, when it opens, then it shows the four tabs (Packs, Derpdates, Messages, Me) with Bagel Fat One and DM Sans and the Sunny Scrappy colours.
- Given the design tokens, when the contrast test runs, then every text and background pair in use passes WCAG AA, on every city theme.
- Given the component kit, when a screen is built, then buttons, cards, chips, inputs, sheets, toasts, the verified badge and the mascot come from one shared library.
- Given Brad's Android phone, when a pull request merges, then he can install the preview build from the Play internal testing track.

**F-6 Observability and kill switches** · ADR 008

- Given the app crashes on staging, when Brad opens Sentry, then he sees the crash with an anonymous member ID and no personal details.
- Given a feature flag is turned off in `feature_flags`, when the app next opens, then that feature is hidden without a new build.

**Phase 0 end check:** a blank app with the Derps look installs on Brad's phone from CI, and the privacy guard is green.

## Phase 1: Get started

**GS-1 Welcome and guest browsing** 🎨 · ONB-1 · S-01

- Given a first-time visitor, when the app opens, then the Welcome screen shows the mascot, the tagline and two choices: get started or look around.
- Given a guest, when they look around, then they see sample Packs and a sample deck labelled as examples, and joining, liking, messaging or planning asks them to sign in.

**GS-2 Sign in with Google or email code** · ONB-2 · S-03

- Given a guest, when they choose Google, then they are signed in with their Google account and returned to where they were.
- Given a guest, when they enter an email, then a 6-digit code arrives and signs them in; a wrong code three times waits 1 minute.
- Given a signed-in member, when they close and reopen the app, then they stay signed in, with the session kept in secure storage.

**GS-3 Age and terms gate** 🎨 · ONB-3 · S-04

- Given a new sign-in, when they enter a date of birth under 18, then no profile is created and they see a kind, final message.
- Given 18 or older, when they accept the terms and privacy policy, then the profile is created and the acceptance date is stored.

**GS-4 Add a pet, camera first** 🎨 · ONB-4 · S-05

- Given a new member, when they add a pet, then the camera opens first and they can switch to the gallery.
- Given a photo, when it uploads, then GPS and other EXIF data are stripped on the phone and again on the server.
- Given the pet form, when they save, then name, species (dog or cat), breed, age, size and up to three vibes are stored and the pet appears on Me.
- Given a member with one pet, when they tap Add another pet, then they can add more, and the active pet switcher appears on Packs, Derpdates and Me.

**GS-5 Home area** 🎨 · ONB-5 · S-02

- Given a member, when they pick a neighbourhood or allow location once, then the server stores a point snapped to about 500 m in the private schema and shows only the neighbourhood name back.
- Given a member outside Ventura County, when they set their area, then they see a "not in your area yet" screen with a waitlist option, not an empty app.

**GS-6 ID verification with Stripe Identity** 🎨 · TS-1 to TS-5 · S-06

- Given an unverified member, when they try to message, post in a Pack, post a Pack Walk, RSVP or propose a meetup, then a sheet explains why verification is needed and offers to start it.
- Given consent, when they finish the Stripe Identity check, then the webhook verifies Stripe's signature, stores status, date, 18+ result and the Stripe reference only, and the badge appears within a minute.
- Given a failed or abandoned check, when they come back, then they can try again and see a plain reason.
- Given the database, when an unverified member inserts a message, Pack post, walk, RSVP or proposal directly through the API, then the security rule refuses it.
- Given any account, when staff or the member look, then no ID image or selfie exists anywhere in Derps.

**GS-7 Me, settings and account deletion** 🎨 · ONB-6, NTF-2 · S-40, S-41

- Given a member, when they open Me, then they see their pets, verified badge, settings, Safety Center and sign out.
- Given a member, when they delete their account and confirm, then they are signed out, their content is hidden at once, personal data is deleted or anonymised within 30 days, and Stripe is asked to delete the verification record.
- Given a member, when they ask to export their data, then they receive a download of their profile, pets, messages and meetups.

**Phase 1 end check:** Brad can sign up, add his pets, set his area and get verified on staging, on his own phone.

## Phase 2: Packs

**PK-1 Regions, neighbourhoods and founding Packs** · PCK-5 · portal P-07

- Given the regions table, when Ventura County is set up, then its cities carry their colour themes (Ventura Pacific, Ojai Pink, Oxnard Chili, Thousand Oaks Agave, Camarillo Marigold) and the app themes itself by the member's area.
- Given an admin, when they create founding Packs for a region, then those Packs show a "Run by Derps" label.
- Given production, when seed data is checked, then no fake pets or fake members exist there.

**PK-2 Packs home with suggestions** 🎨 · PCK-1 · S-10

- Given a member with an active pet, when they open Packs, then they see My Packs first, then suggested Packs ranked by breed, species, vibe and neighbourhood fit, each with member count and recent activity.
- Given a cat, when suggestions load, then cat Packs and mixed Packs show, never dog-only Packs.
- Given no suggestions nearby, when home loads, then it shows founding Packs and an invite prompt, never an empty screen.

**PK-3 Pack detail, join and leave** 🎨 · PCK-2 · S-11, S-12

- Given a Pack, when a member opens it, then they see its name, type, members' pets, upcoming walks and the photo wall preview.
- Given a member, when they tap Join, then they are a member in one tap, with no approval, and the Pack moves to My Packs.
- Given a member who leaves, when they leave, then they stop getting its messages and notifications.
- Given join limits, when a member joins more than 20 Packs a day, then the server refuses with a friendly message.

**PK-4 Pack chat** 🎨 · PCK-3, CH-1, CH-2 · S-13

- Given a verified Pack member, when they send a message or photo, then other members see it in real time.
- Given a non-member, when they query Pack messages, then the security rule returns nothing.
- Given a message with a phone number or street address, when it is saved, then the server blurs it for everyone else.
- Given poor signal, when a message can't send, then it shows as waiting and sends when back online.

**PK-5 Pack photo wall** 🎨 · PCK-3 · S-12

- Given a verified member, when they post a photo, then it appears on the wall with their pet's name, GPS data stripped.
- Given any photo, when a member taps the menu, then they can report it.

**PK-6 Pack Walks with RSVP** 🎨 · PCK-4 · S-14, S-15

- Given a verified member, when they post a walk, then they pick a time and a venue from the venue list, and an optional cap.
- Given a walk, when members view it, then they see the venue's location and who is going, never anyone's home area.
- Given a member, when they RSVP, then the count updates, they can cancel, and the host sees the list.
- Given a full walk, when another member tries to RSVP, then they can join a waitlist.
- Given a walk the host cancels, when it is cancelled, then everyone who RSVPed is told.

**Phase 2 end check:** Brad can join a Pack, chat in it and RSVP to a walk on his phone, and the privacy guard is still green.

## Phase 3: Derpdates and chat

**DD-A Personality quiz and Vibe Card** 🎨 · DD-1 · S-20, S-21

- Given a pet without a quiz, when the member opens Derpdates, then they are asked to take the short quiz in the dog or cat version that fits.
- Given a finished quiz, when results save, then a Vibe Card shows the pet's top traits and can be shared as an image with no location in it.

**DD-B The deck** 🎨 · DD-2, DD-4, DD-6 · S-22, S-23, S-25

- Given a pet with a quiz, when the deck loads, then the server returns pets that pass hard filters both ways, ranked by the engine, excluding blocked members and pets already swiped.
- Given any card, when it shows, then it has plain-language match reasons and a distance band (under 1 mile, 1 to 3, 3 to 5, 5 to 10, 10+), never an exact distance.
- Given the deck response, when the privacy guard scans it, then it finds no coordinates.
- Given few nearby pets, when the deck runs out, then an honest empty state offers to invite a friend or widen filters. No fake pets.
- Given a 2-year-old mid-range Android phone, when the member swipes, then the deck holds 60 frames per second.

**DD-C Swipe, Boop and undo** 🎨 · DD-3 · S-22

- Given a card, when the member swipes right or taps Like, then it counts as a like; left or Pass counts as a pass. A one-time hint shows on the first visit.
- Given one Boop a day, when they Boop, then the other owner sees it first in their deck, and the button rests until tomorrow.
- Given a swipe, when they tap Undo, then the last swipe is reversed, unless it made a match.
- Given rate limits, when a member likes more than the daily cap, then the server refuses with a friendly message.

**DD-D Match moment** 🎨 · DD-5 · S-24

- Given a mutual like, when it happens, then both members see the match moment: treats rain for about 3 seconds, both pets bounce, the phone buzzes twice, and one action reads Say hi.
- Given reduced motion is on, when a match happens, then a still version shows with no falling treats.

**DD-E Match chat** 🎨 · CH-1, CH-2, CH-3, CH-4 · S-30, S-31

- Given a match, when either verified member writes, then the other sees it in real time, with photos supported.
- Given a message with contact details, when it is saved, then it is blurred until both sides tap Share contact.
- Given any message or profile, when a member taps the menu, then they can block or report; blocking hides both members from each other everywhere.
- Given a match with no messages for 7 days, when the reminder job runs, then it expires; pairs with 2 or more meetups become Pals and never expire.
- Given the Messages tab, when it opens, then match chats and Pack chats are listed together, newest first.

**Phase 3 end check:** two test accounts on two phones can match, see the celebration and chat in real time.

## Phase 4: Meetups and notifications

**MT-1 Propose a meetup from chat** 🎨 · MP-1 · S-32

- Given a match chat, when a verified member taps Plan a meetup, then they pick a time and a venue, with quiet venues suggested first for pets marked reactive.
- Given a proposal, when the other member sees it, then they can accept, decline or suggest another time or place, and the card updates for both in real time.

**MT-2 Calendar, reminder and check-in** 🎨 · MP-2 · S-33

- Given an accepted meetup, when either member taps Add to calendar, then the event has the venue's address and no one's home area.
- Given a meetup, when it is 1 hour away, then both members get a reminder with a link to the Safety Center's first-meetup tips.
- Given the meetup window, when a member taps I'm here, then their check-in is recorded; when both check in, the meetup counts as happened.

**MT-3 Private feedback and trust** 🎨 · MP-3 · S-33

- Given a meetup that happened, when it ends, then each member is asked privately how it went, with a report shortcut for anything serious.
- Given feedback, when it is saved, then the other member never sees it, and it adjusts the trust score used in ranking.
- Given 2 meetups between the same pair, when the second is checked in, then the match becomes Pals.

**MT-4 Push notifications** · NTF-1

- Given permission, when a member gets a match, message, meetup proposal, meetup reminder or Pack Walk change, then a push arrives within a minute and opens the right screen.
- Given a member who declines permission, when the app runs, then everything still works, with in-app badges instead.
- Given push tokens, when a member signs out or deletes their account, then their tokens are removed.

**MT-5 Notification settings and quiet hours** 🎨 · NTF-2 · S-41

- Given settings, when a member turns off a type, then no push of that type is sent.
- Given quiet hours (default 10 PM to 7 AM local), when a push would fire, then it waits until quiet hours end, except meetup reminders the member opted into.

**MT-6 Safety Center** 🎨 · TS-8 · S-42

- Given Me or a meetup card, when a member opens the Safety Center, then they see first-meetup tips, how to report, and emergency guidance, in the calmer tone from the copy deck.

**Phase 4 end check:** on two phones, a match becomes a proposed, accepted, reminded and checked-in meetup, with push at each step.

## Phase 5: Trust and Safety portal

This phase can start once Phase 1 is done, and must be finished before the closed beta.

**TS-A Reporting from the app** 🎨 · TS-6, TS-7, TS-9 · S-13, S-23, S-31

- Given any profile, pet, message, Pack post, photo, walk or meetup, when a member taps Report, then they pick a plain-words reason, can add screenshots, and get a confirmation.
- Given a report, when it is saved, then it captures the reported content as it was at that moment, even if later deleted.
- Given a high-severity reason (threat, minor, animal harm), when it is saved, then Brad gets a push alert right away.

**TS-B Staff sign-in and roles** · TSP-6 · P-01

- Given a staff account, when it signs in to the portal, then two-factor sign-in is required.
- Given each role (viewer, moderator, senior moderator, admin), when they try an action above their role through the portal or the API, then the database refuses it.

**TS-C Report queue** · TSP-1 · P-02, P-03

- Given open reports, when a moderator opens the queue, then reports are sorted by severity then age, with the content, its context and the target response time showing.

**TS-D Member view** · TSP-2 · P-04

- Given a member, when staff open their record, then they see pets, Packs, reports made and received, verification status and past actions.
- Given a senior moderator, when they request the ID record from Stripe, then the request is logged in the audit log before anything is shown.

**TS-E Actions** · TSP-3 · P-05

- Given a report, when staff dismiss, warn, hide, mute, suspend or ban, then a reason is required, the member is told in plain words, and the action and the audit entry are saved together or not at all.
- Given a moderator, when they suspend for more than 7 days or ban, then the portal refuses; a senior moderator can.

**TS-F Appeals** 🎨 · TSP-4 · P-06

- Given an action against them, when a member appeals from the app, then they can appeal once, and a different staff member reviews it.

**TS-G Audit log** · TSP-5

- Given any staff action or ID-record view, when it happens, then an audit entry is written that no one, including admins, can edit or delete.
- Given an admin, when they open the audit log, then they can filter by staff member, member and date, and export it.

**TS-H Admin tools** · TSP role table · P-07

- Given an admin, when they add staff, change roles, or manage regions and founding Packs, then the change is logged.

**Phase 5 end check:** Brad reports a test message from his phone, gets the alert, handles it in the portal, and the member sees the outcome.

## Phase 6: Beta and launch

**LA-1 Quality pass**

- Given a 2-year-old mid-range Android phone, when the app cold-starts, then it is usable in under 3 seconds.
- Given the largest font size and TalkBack, when Brad walks the four core flows, then nothing is clipped and every control is announced.
- Given airplane mode, when a member uses each tab, then they see a clear offline state and nothing is lost.

**LA-2 Success metrics dashboard** · PRD success metrics

- Given PostHog, when Brad opens the Derps dashboard, then he sees activation, verification, first match, first meetup, repeat meetup, retention and safety against their targets, and can export the raw events.

**LA-3 Production environment** · architecture: environments

- Given Brad has upgraded production to Supabase Pro in US West, when the first release pull request is approved, then migrations run there after a confirmed backup, and Stripe Identity switches from sandbox to live keys held only in the server secret store.

**LA-4 Play Store listing and data safety** 🎨 · REL-3, REL-4

- Given the store listing, when Brad reviews it, then the screenshots, description and feature graphic follow the brand and copy deck.
- Given the data safety form, when it is filled, then it matches what the app actually collects, including the selfie match as biometric data.

**LA-5 Closed Ventura beta**

- Given 12 or more Ventura owners opted in, when the closed test runs for at least 2 weeks, then crash-free sessions stay above 99.5% and every level 1 and 2 issue is fixed.
- Given beta feedback, when it comes in, then Claude Code sorts it into the backlog in plain English for Brad to rank.

**LA-6 Launch**

- Given Brad's go-ahead, when the production release starts, then it rolls out at 10%, 50%, then 100% over about 3 days if health holds.

**Brad's to-dos that this phase depends on** (none of these can be done by Claude Code):

- Google Play business account, which needs a registered company and a D-U-N-S number. Start in Phase 0, since it can take weeks.
- Stripe account with the Identity sandbox, and later live mode.
- Free Supabase staging project in US West, then production on Pro before the beta. Pause or delete one unused free project first.
- Privacy policy and terms, ideally reviewed by a lawyer, covering California privacy law and biometric consent.
- Recruiting the 12+ beta owners.

**Phase 6 end check:** Derps is live on Google Play for Ventura County.

## Later

These are planned but not part of the v1 launch. Each gets full stories when its turn comes.

| Item | When | Notes |
| --- | --- | --- |
| Places to Meet map (MP-4) | Stretch goal; after launch if Phase 6 runs long | Reuses the MapLibre style and venue cache; amenities confirmed only by check-ins |
| iOS release (REL-5) | About 4 weeks after Android is stable in production | Apple Developer account, Sign in with Apple, an iPhone to test on, App Store review. The code is already cross-platform |
| Next counties | When Ventura activity supports it | Santa Barbara, Los Angeles, Kern. A new region is data, not code |
| Pack roles, recurring walks, post-walk photo recap | After launch, ranked with beta feedback | From the PRD's Later column |
| Adoption marketplace | Last phase | Stays behind its feature flag; needs its own requirements and safety review |
