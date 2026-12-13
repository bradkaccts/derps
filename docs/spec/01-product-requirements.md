# Derps v1 product requirements

Dec 12, 2026 · @Brad Kerr

## Summary

Derps v1 is an Android-first native app that gets dog and cat owners in Ventura County started, matched with compatible pets nearby, and out meeting in real life. It ships Packs (low-commitment local groups) as the home screen, Derpdates (one-to-one pet matching) as a tab, plus chat, a meetup planner and a map of places to meet. There is no revenue in v1.

Tagline: "Let your pet make the first move." The tone is friends-first with a wink, in the "Sunny Scrappy" look: never too techy, then never too cutesy.

v1 is done when a new owner can go from install to a confirmed first meetup in one sitting, and feels safe doing it.

## Users and the problem

Owners want their pets to have friends, and want company themselves, but meeting strangers through general social apps feels awkward or unsafe. Dog parks are a lottery: you can't tell in advance whether another pet will get along with yours.

| Persona | Who they are | What they need from v1 |
| --- | --- | --- |
| New-in-town Nia | 28, moved to Oxnard with a young lab mix, knows nobody | Find local regulars fast, without committing to a one-to-one meetup with a stranger |
| Careful Carlos | 41, owns a reactive rescue dog | Filter out bad matches before meeting, meet somewhere quiet, know the other person is real |
| Cat person Kim | 33, indoor cat, curious about cat socials and sitters | A place for cats that isn't an afterthought; Packs for breed and neighbourhood |
| Pack starter Pete | 55, retired, already walks with neighbours | Easy tools to gather a group walk and invite people |

The common thread: they want low pressure first, then a real meetup once trust is there. That is why Packs come first and Derpdates second.

## v1 scope

v1 covers getting started, getting matched and getting out. Anything that doesn't serve one of those three waits.

| Area | In v1 | Later |
| --- | --- | --- |
| Accounts | Google and email sign-in on Android; Apple added with iOS; 18+ age gate; terms acceptance; account deletion | Phone sign-in |
| Verification | ID verification through a vendor (see Trust and safety) | Pet vaccination document checks |
| Pets | Dogs and cats; real photo upload; multiple pets per owner; active pet switcher | Birds, reptiles, small animals |
| Personality | Shorter quiz with dog and cat versions; shareable Vibe Card | Learned compatibility model |
| Packs (home) | Suggested Packs by breed, vibe and neighbourhood; one-tap join; Pack chat; photo wall; simple Pack Walks with RSVP | Pack roles, recurring walks, Pack-to-Pack events |
| Derpdates (tab) | Swipe deck, Boop, match moment, compatibility reasons, distance bands only | Twin Finder |
| Chat | One-to-one match chat and Pack chat, realtime, contact-detail blur, block and report | Voice notes, video |
| Meetups | Propose time and venue, calendar export, check-in, private feedback | Post-walk photo recap |
| Map | Places to Meet with venue pins and check-in-confirmed amenities (stretch goal) | Packs and events on the map, "who's at the park" |
| Notifications | Push for matches, messages, meetup reminders, Pack Walk RSVPs | Digest emails |
| Safety | In-app Safety Center; separate Trust and Safety portal for staff | Automated moderation models |
| Regions | Ventura County, with a regions table so counties open without code changes | Santa Barbara, Los Angeles, Kern |

Out of scope for v1: adoption marketplace (last phase), payments and any monetisation, owner dating, breeding or stud matching, Moments feed, Pawsport and quests, web app.

## Core user journeys

A new owner gets started in five steps, then reaches a meetup through either a Pack Walk or a Derpdate.

```mermaid
flowchart LR
  A[Install and look around] --> B[Sign in, 18+ and terms]
  B --> C[Add pet, camera first]
  C --> D[Pick home area]
  D --> E[Join a Pack]
  E --> V{Verified?}
  V -- no --> W[Verify ID] --> V
  V -- yes --> P1[Pack path: RSVP to a Pack Walk]
  V -- yes --> P2[Derpdates path: quiz, swipe, match, chat]
  P1 --> M[Meetup and check-in]
  P2 --> M
```

The Packs path is the low-pressure default; Derpdates is there for owners who want a one-to-one match. Verification sits before any contact, so both paths start from trust. The UX spec will cover each step screen by screen.

## Feature requirements

Each requirement has an ID so stories, tests and pull requests can point back to it. Full user stories with acceptance criteria come in the backlog document.

**Onboarding and accounts (ONB)**

- ONB-1: Browse sample Packs and the deck as a guest; sign-in is asked for only when you join, like, message or plan.
- ONB-2: Sign in with Google or email magic link on Android. Apple sign-in ships with iOS.
- ONB-3: Confirm 18 or older and accept terms before creating an account.
- ONB-4: Add a pet camera-first: photo, name, species, breed, age, size, vibes.
- ONB-5: Pick a home neighbourhood; the app stores it as a coarse area, never as an exact point.
- ONB-6: Delete your account and data from inside the app, as Google Play requires.

**Packs (PCK)**

- PCK-1: Home shows suggested Packs by breed, species, vibe and neighbourhood, with a member count and recent activity.
- PCK-2: Join or leave in one tap. Joining needs no approval in v1.
- PCK-3: Each Pack has a group chat and a photo wall.
- PCK-4: Any verified member can post a Pack Walk with a time and a venue; members RSVP and get a reminder.
- PCK-5: Founding Packs are seeded per region before launch, so home is never empty.

**Derpdates (DD)**

- DD-1: A short personality quiz, in a dog and a cat version, gates the deck and produces a Vibe Card.
- DD-2: The deck shows pets that pass hard filters both ways, ranked by the existing engine.
- DD-3: Pass, Like and one Boop a day. Undo the last swipe.
- DD-4: Each card shows plain-language reasons for the match and a distance band, never an exact distance.
- DD-5: A mutual like creates a match and a match moment with one action: Say hi.
- DD-6: No fake pets in production. A thin deck shows an honest empty state and an invite prompt.

**Chat (CH)**

- CH-1: Realtime chat per match and per Pack, with photos.
- CH-2: Phone numbers and addresses are blurred until both sides agree to share.
- CH-3: Block and report from any message or profile.
- CH-4: Unanswered matches expire after 7 days; pairs with 2 or more meetups become Pals and never expire.

**Meetups and places (MP)**

- MP-1: Propose a time and venue from chat; the other side accepts, declines or suggests another.
- MP-2: Add to calendar, get a reminder, check in on arrival.
- MP-3: After a meetup, give private feedback that feeds a trust score.
- MP-4 (stretch): A map of places to meet, with amenities confirmed only by visitor check-ins.

**Notifications (NTF)**

- NTF-1: Push for new match, new message, meetup proposal, meetup reminder and Pack Walk changes.
- NTF-2: Each type can be turned off in settings, with quiet hours.

## Trust and safety

Every member is 18 or older and ID-verified before they can contact anyone, and staff handle reports in a separate portal with role-based permissions and a full audit log.

**ID verification (TS-1 to TS-5)**

- TS-1: Verification uses a third-party vendor (a photo of a government ID plus a selfie match). Candidates: Stripe Identity (about €1.25 per check, first 50 free, [source](https://stripe.com/ie/identity)), Persona, Veriff. The vendor is chosen in the architecture doc.
- TS-2: Derps stores the result, not the documents: verified yes or no, the date, confirmed 18+, and the vendor's reference ID. ID images and selfies stay with the vendor under a fixed retention period, so they can be produced for a legal request or a serious incident without sitting in our database.
- TS-3: Verified members get a visible badge on their profile and pets.
- TS-4: Verification is required before contacting anyone. Members can browse and join Packs without it, but must verify before messaging, posting in a Pack, posting a Pack Walk, RSVPing or proposing a meetup.
- TS-5: The selfie match counts as biometric data under California privacy law, so consent is explicit, explained in plain words, and covered in the privacy policy.

**Member safety tools (TS-6 to TS-9)**

- TS-6: Block and report from any profile, pet, message, Pack post or meetup.
- TS-7: Report reasons in plain words (harassment, unsafe meetup, fake profile, animal welfare, selling or rehoming, other), with optional screenshots.
- TS-8: A Safety Center with first-meetup tips and emergency guidance, in a calmer tone than the rest of the app.
- TS-9: Server-side rate limits on likes, messages, Pack joins and reports.

**Trust and Safety portal (TSP-1 to TSP-7)**

A separate web app for staff only, built on the same Supabase backend. Members never see it.

| Role | Can do |
| --- | --- |
| Viewer | Read reports and member records; no actions |
| Moderator | Work the report queue; warn, hide content, mute; suspend up to 7 days |
| Senior moderator | Everything a moderator can do; ban; handle disputes and appeals; request vendor ID records |
| Admin | Everything; manage staff and roles; manage regions and founding Packs |

- TSP-1: A report queue sorted by severity, then age, with each report showing the reported content and context.
- TSP-2: A member view with their pets, Packs, reports made and received, verification status and past actions.
- TSP-3: Actions: dismiss, warn, hide content, mute, suspend, ban, each with a required reason.
- TSP-4: Disputes and appeals: a member can appeal an action once; a different staff member reviews it.
- TSP-5: Every staff action and every view of ID records is written to an audit log nobody can edit.
- TSP-6: Staff sign in with two-factor authentication; roles are enforced in the database, not only in the portal.
- TSP-7: Target response times: urgent safety reports within 4 hours, everything else within 48 hours. Brad staffs the portal at launch, so urgent reports also send a push alert to his phone. As volume grows, a moderation team in the Philippines can cover US overnight hours; their access follows least privilege, and ID records stay limited to senior moderators.

## Platform and release plan

v1 is written once for both platforms but released on Android first, so Brad can test on his own phone and we take on one app store at a time.

Expo builds Android and iOS from the same code, so writing for both costs little extra. What iOS adds is the release work: an Apple Developer account (about $99 a year), Sign in with Apple, an iPhone to test on, and App Store review. Those wait until Android is live and steady.

- REL-1: All code stays cross-platform. No Android-only libraries without a decision record.
- REL-2: CI builds both platforms on every change, so iOS never quietly breaks.
- REL-3: Android testing runs in three stages: internal testing (Brad and the team), closed testing (local beta owners), then production.
- REL-4: Google Play needs an account deletion option and a data safety form before release.
- REL-5: iOS follows in a later release, once Android has run in production for at least 4 weeks.

Google Play rule to plan around: a personal developer account created after 13 November 2023 must run a closed test with at least 12 testers, opted in for 14 days in a row, before it can publish to production ([source](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)). Derps will publish from a business (organisation) account, which avoids this rule. Setting it up needs a registered company and a D-U-N-S number, which can take a few weeks, so it starts in Phase 0. We still run a closed Ventura beta with at least 12 local owners before launch, because it is good practice.

## Success metrics

The one number that matters is meetups that happen: v1 succeeds if verified members meet in person and come back to do it again. Targets below are agreed starting points for the Ventura beta, to revisit after the first 4 weeks of real data.

| Metric | Definition | Proposed target |
| --- | --- | --- |
| Activation | New accounts that add a pet and join a Pack on day 1 | 60% |
| Verification | Accounts that finish ID verification within 7 days | 50% |
| First match | Verified members with a match or a Pack Walk RSVP within 7 days | 40% |
| First meetup | Verified members who check in at a meetup or Pack Walk within 30 days | 20% |
| Repeat meetup | Members with a first meetup who meet again within 30 days | 50% |
| Retention | Members active in week 4 | 30% |
| Safety | Reports per 100 meetups; urgent reports handled within 4 hours | Under 2; 95% |

Analytics follow Brad's rule: open-source tools Brad can self-host or export from, so he can see the raw events and logs himself. Proposed: PostHog for product analytics and Sentry for crash reports, both open source and self-hostable.

## Non-functional requirements

These apply to every feature and are checked on every pull request.

| Area | Requirement |
| --- | --- |
| Location privacy | No exact coordinates ever leave the server for another member. Other members see distance bands and neighbourhood names only, enforced by database rules, with a test that fails if a coordinate is returned |
| Data access | Every table has row-level security; members can read only what the product shows them |
| Accessibility | WCAG 2.2 AA: 48 dp touch targets, screen reader labels, text scaling to 200%, reduced motion respected, contrast checked on every city theme |
| Performance | Cold start under 3 seconds and deck swipes at 60 fps on a mid-range Android phone (about $250, 2 years old) |
| Offline and poor signal | Clear offline state; messages queue and send when back online; nothing is lost silently |
| Reliability | 99.5% monthly uptime for the backend; crash-free sessions above 99.5% |
| Privacy law | California privacy (CCPA/CPRA) rights: see, export and delete your data; plain-language privacy policy |
| Content | No fake or seeded pets in production; founding Packs are labelled as run by Derps |
| Observability | Errors, logs and product events reachable by Brad without a developer, through open-source tools |
| Environments | Separate development, staging and production backends; test data never touches production |

## Decisions

**Made**

| Decision | Choice |
| --- | --- |
| App type | Native app built with Expo (React Native), reusing the tested matching engine |
| Backend | Supabase project Brad owns (chosen over Neon); keep and reuse existing tables, chat, meetups and venue function. Free plan now; production moves to Pro ($25 a month) before the beta |
| Launch area | Ventura County, then Santa Barbara, Los Angeles and Kern |
| Species | Dogs and cats only |
| Home screen | Packs; Derpdates is a tab |
| First platform | Android first, cross-platform code throughout; published from a Google Play business account |
| Sign-in | Google and email on Android; Apple added with iOS |
| Age | 18+ only |
| Verification | ID verification through a vendor, required before contacting anyone; Derps keeps the result, not the documents |
| Moderation | Separate Trust and Safety portal with roles and an audit log; Brad staffs it at launch, with a Philippines-based team added as Derps scales |
| Environments | Development runs locally with the Supabase CLI; a free hosted project for staging; production on Pro from the beta |
| Money | No revenue in v1; revisit after the MLP if member numbers grow |
| Tools | Open-source, self-hostable analytics and crash reporting |
| Claude Code autonomy | Merges on its own once checks pass; Brad reviews major UX changes; every change explained in plain English |

**Open**

- [x] Do the personas match the owners you expect in Ventura? Edit them freely.
- [x] Are the success targets the right order of magnitude?
- [x] Who staffs the Trust and Safety portal at launch, and can we meet the 4-hour urgent target?
