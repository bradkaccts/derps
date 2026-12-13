# Derps v1 UX spec

Dec 12, 2026 · @Brad Kerr

## Summary

Derps v1 has four tabs (Packs, Derpdates, Messages, Me) and about 20 screens, all built to get a new owner from install to a first meetup in one sitting. This spec says what each screen is for, what it shows, what you can do there and how it behaves when empty, loading or broken. The mockups show what it looks like. Claude Code starts building only after Brad approves both.

It builds on the [product requirements](https://claude.ai/artifact/L3RrBrfFixMmkprTGiDPUS) (requirement IDs such as PCK-1 point there) and the [look and feel board](https://claude.ai/artifact/VdYt5VMEajrLnYGbeZojur).

**Design principles**

1. **Pets are the heroes.** The pet's face, name and vibe lead every screen; the owner is a small "walked by" line.
2. **One thumb.** Primary actions sit in the bottom half of the screen; every target is at least 48 dp.
3. **Low pressure first.** Packs before one-to-one; joining is one tap; nothing asks for more than it needs yet.
4. **Trust shows, safety stays calm.** Verified badges are visible; safety screens drop the jokes and slow down.
5. **Honest, never fake.** No seeded pets or invented activity; empty states say so and offer a next step.
6. **Jokes in the margins.** Humour lives in empty states, notifications and celebrations. Buttons stay plain.

## Navigation

The app opens on Packs. Four tabs sit at the bottom on every main screen: Packs, Derpdates, Messages and Me.

```mermaid
flowchart TB
  S01[S-01 Welcome] --> S02[S-02 Location ask] --> TABS
  subgraph TABS[Four tabs]
    PK[Packs: S-10 to S-15]
    DD[Derpdates: S-20 to S-25]
    MS[Messages: S-30 to S-33]
    ME[Me: S-40 to S-43]
  end
  TABS -. join, like, message or plan .-> S03{{S-03 Sign-in sheet + S-04 Age and terms}}
  S03 --> S05[S-05 Add pet]
  TABS -. contact actions .-> S06{{S-06 Verify ID gate}}
```

The sign-in and verification gates aren't places you navigate to. They appear only when an action needs them, then return you to what you were doing.

## Key flows

**F1. First run: install to joined Pack (target under 3 minutes)**

1. Welcome screen: mascot, tagline, "Add my pet" and "I already have an account".
2. Location permission, asked with a plain reason first ("We use this to find Packs near you. Other people only ever see your neighbourhood."). If declined, pick a neighbourhood from a list.
3. Guest Packs home: real Packs nearby, read-only. Tapping Join, Like, Message or Plan opens the sign-in sheet.
4. Sign-in sheet: Continue with Google, or email (magic link). Then a date-of-birth check (18+) and terms acceptance on one screen.
5. Add your pet, camera first: photo, name, dog or cat, breed (searchable, "Mixed" allowed), age, size, up to 3 vibes. Skippable fields are marked.
6. Back to the Pack they tapped, now joined. A light celebration: "Biscuit joined Harbor Walkers."

**F2. Verification (before first contact, TS-4)**

1. Triggered the first time someone taps Message, Post, Plan a Pack Walk, RSVP or Propose a meetup.
2. Explainer sheet: why ("Everyone you talk to here is a verified adult"), what (photo of ID plus a selfie), where it goes ("Your ID stays with our verification partner. We only keep a yes."), about 2 minutes.
3. Vendor's capture flow opens in-app.
4. Result: Verified (badge appears, the original action continues), Pending ("Usually a few minutes; we'll notify you"), or Couldn't verify (retry once, then contact support).

**F3. Pack Walk: from Packs home to a meetup**

1. Packs home shows a Pack Walk card in a joined Pack.
2. Pack Walk detail: when, where (venue and small map), host, who's going (pets first), RSVP.
3. RSVP → add to calendar option, and a reminder 1 hour before.
4. On arrival (geofence or manual): Check in.
5. After: optional private feedback; Pack photo wall prompt.

**F4. Derpdate: from first swipe to a meetup**

1. First visit to Derpdates: quiz intro, then 10 to 12 questions (dog or cat version), each with "Not sure".
2. Vibe Card result, with Share.
3. Deck: pet cards with photo, name, age, vibes, compatibility reasons and a distance band. Pass, Like, Boop (1 a day). Undo the last swipe.
4. Mutual like → match moment: "It's a match! Say hi."
5. Chat (verification gate if not yet verified). Contact details stay blurred until both agree.
6. Propose meetup from chat: pick venue and time → the other side accepts, declines or suggests another.
7. Reminder, check-in, private feedback. Two meetups make them Pals.

## Screen specs

Every screen has an ID (S-xx) that stories and mockups point to. Every list screen must design four states: loading (skeleton, never a spinner on a blank page), empty (honest, with one next step), error (what happened, Retry) and offline (cached content plus a banner).

**Onboarding and account**

| ID | Screen | Shows | Main actions | Notes and states |
| --- | --- | --- | --- | --- |
| S-01 | Welcome | Mascot on Marigold, wordmark, tagline, one line of promise | Add my pet; I already have an account | No sign-in wall; leads to guest Packs |
| S-02 | Location ask | Why we ask, privacy line | Allow; Choose neighbourhood instead | Declined → neighbourhood picker |
| S-03 | Sign-in sheet | Bottom sheet over the current screen | Continue with Google; Continue with email | Returns to the action that triggered it |
| S-04 | Age and terms | Date of birth, terms and privacy links | Agree and continue | Under 18 → polite block, no account kept |
| S-05 | Add pet | Camera viewfinder first, then a short form | Take photo; Choose from library; Save | Required: photo, name, species. Others skippable. Owners can add several pets: "Add another pet" sits beside Save here, and Me always has Add pet. One pet is active at a time and switches from Me or the header |
| S-06 | Verify ID | Explainer, then vendor flow, then result | Start; Not now | Pending and failed states (F2) |

**Packs (tab 1, home)**

| ID | Screen | Shows | Main actions | Notes and states |
| --- | --- | --- | --- | --- |
| S-10 | Packs home | Greeting, city chip, "Happening today" Pack Walks, my Packs, suggested Packs | Open Pack; I'm in (RSVP); Find more Packs | Empty (no Packs joined): suggested list only. City chip sets the city color theme |
| S-11 | Find Packs | Search, filter chips (breed, dogs, cats, neighbourhood, vibe) | Join; Open | No results → "Start this Pack" (v1: request form to Derps) |
| S-12 | Pack detail | Cover color, name, member count, upcoming walks, photo wall, chat entry | Join or Leave; Chat; Plan a Pack Walk; Report | Founding Packs show "Run by Derps" |
| S-13 | Pack chat | Group thread with pet avatars | Send text or photo; Report message | Verification gate on first send |
| S-14 | Pack Walk detail | Time, venue with mini map, host, who's going (pets first), notes | I'm in or Can't make it; Add to calendar; Check in (on the day) | Cancelled walk state; past walk shows photo recap prompt |
| S-15 | Plan a Pack Walk | Venue picker, date and time, short note, max size (optional) | Post walk | Verified members only |

**Derpdates (tab 2)**

| ID | Screen | Shows | Main actions | Notes and states |
| --- | --- | --- | --- | --- |
| S-20 | Quiz | One question per screen, progress bar, "Not sure" | Answer; Back; Save and finish later | Dog and cat versions; resumable |
| S-21 | Vibe Card | Pet photo, top 3 traits, a one-line summary | Share; Start matching | Shareable image with Derps mark |
| S-22 | Deck | Pet card stack: photo, name, age, vibes, 2 to 3 match reasons, distance band, verified badge | Swipe or tap Pass, Like, Boop; Undo | Swipe right to like, left to pass (the familiar pattern), with a one-time hint for new users; the buttons do the same. Thin deck: honest empty state and invite. Daily limits shown kindly |
| S-23 | Pet profile | Photos, vibes, Vibe Card, Packs in common, owner first name and badge | Like; Report; Block | Never shows exact location |
| S-24 | Match moment | Both pets bounce while dog biscuits, cookies and fish-shaped cat treats rain down, one button | Say hi; Keep swiping | Reduced-motion version without falling treats |
| S-25 | Filters | Size, age, play style, cats and dogs, distance band | Apply | Hard filters apply both ways (engine rule) |

**Messages (tab 3)**

| ID | Screen | Shows | Main actions | Notes and states |
| --- | --- | --- | --- | --- |
| S-30 | Inbox | Matches and Pack chats in one list, newest first; new matches row on top | Open thread | Expiring matches show days left |
| S-31 | Match chat | Thread, meetup cards inline, safety tip on first open | Send; Propose meetup; Share contact (both must agree); Report; Block | Blurred contact details until both agree |
| S-32 | Propose meetup | Venue list (map optional), date, time | Send proposal | Counter-proposal flow |
| S-33 | Meetup card | Venue, time, status (proposed, confirmed, today, done) | Accept; Suggest another; Add to calendar; Check in | Feedback prompt after |

**Me (tab 4)**

| ID | Screen | Shows | Main actions | Notes and states |
| --- | --- | --- | --- | --- |
| S-40 | Me | Active pet switcher, my pets, verification status, Pals, upcoming meetups | Edit pet; Add pet; Settings | Unverified: gentle verify card |
| S-41 | Settings | Notifications (per type, quiet hours), privacy, blocked list, Safety Center, help | Delete account; Download my data; Sign out | Delete is two steps with a clear warning |
| S-42 | Safety Center | First-meetup tips, emergency guidance, how reporting works | Report something; Call 911 | Calm tone, no jokes |
| S-43 | Places to Meet (stretch) | Map with venue pins, filters, check-in-confirmed amenities | Open venue; Propose here | Reached from Propose meetup and Pack Walk planning |

## Interaction patterns

- **Navigation:** a bottom tab bar with four tabs that never changes. Detail screens push from the right; sheets (sign-in, filters, report) rise from the bottom and close with a swipe down. Android back always works.
- **Gestures:** swipe left or right on the deck, with matching buttons for anyone who can't or won't swipe. Pull to refresh on lists. No hidden long-press-only actions.
- **Haptics:** light tick on Like and RSVP, stronger buzz on a match, none on errors.
- **Motion:** short and springy (150 to 250 ms). Celebrations go big: a match rains dog biscuits, cookies and fish-shaped cat treats down the whole screen for about 3 seconds, the two pets pop in with a bounce, and the phone gives a happy double buzz. The same treatment, a little smaller, marks a first meetup, a new Pal and joining a first Pack. Everyday screens stay calm so celebrations feel special. Everything respects the system's reduce-motion setting.
- **Notifications:** one per event, grouped per thread, deep-link straight to the screen. Quiet hours default to 10 PM to 8 AM. Copy can wink; the action stays plain.
- **Optimistic updates:** likes, RSVPs and messages show instantly and roll back with a short message if the server says no.
- **Errors:** say what happened and what to do, in one line, with Retry. Never a raw error code.
- **Gates:** sign-in and verification gates always remember the action that triggered them and finish it afterwards.

## Voice and copy

Derps talks like a friend texting: warm, a little dry, never baby talk. The brand copy deck is the source; these are the rules that apply on screen.

| Place | Rule | Example |
| --- | --- | --- |
| Buttons | Plain verb, 1 to 3 words | Join Pack, I'm in, Say hi, Propose meetup |
| Empty states | One wink, one next step | No derps here yet. Be the first weirdo. \[Invite a friend\] |
| Notifications | The pet does the talking | Biscuit has a new friend request. He's being very normal about it. |
| Celebrations | Short, specific, about the pets | It's a match! Biscuit and Luna, this could be big. |
| Errors | Calm, no jokes | That didn't send. Check your connection and try again. |
| Safety and verification | Calm, clear, no jokes | Everyone you talk to here is a verified adult. |

Never: paw puns, "furbaby", exclamation marks in errors, or jokes on safety, reporting, verification or account deletion screens.

## Accessibility and theming

The app meets WCAG 2.2 AA everywhere, including on every city color theme.

- **Contrast:** body text is Night Plum (#2B1D3A) on light colors. White text never sits on Chili (#E4502F) at small sizes, because it falls below 4.5:1; use the deeper Oxnard chili (#C93F1E) or plum text instead.
- **Touch targets:** at least 48 dp, with 8 dp between targets.
- **Screen readers:** every image, icon button and swipe card has a label ("Luna, 2-year-old corgi, playful, about 2 miles away. Like or pass.").
- **Text size:** layouts hold at 200% system text size; nothing is clipped, cards grow taller.
- **Color is never the only signal:** status also has a word or icon.
- **City themes:** each city sets one accent color (Ventura Pacific, Ojai Pink Moment, Oxnard Chili, Thousand Oaks Agave, Camarillo Marigold) used for the city chip, Pack card defaults and celebrations. Text, buttons and the tab bar stay the same everywhere, so the app always feels like one app.
- **Type:** Bagel Fat One for headlines, Pack names and celebrations only; DM Sans for everything else. Dynamic type scales both.
- **Dark mode:** not in v1. The design tokens leave room for it.

## Trust and Safety portal

The portal is a desktop web app for staff, designed for speed and clarity over brand flair: same colors and type, calmer layout, no mascot.

| ID | Screen | Shows | Main actions |
| --- | --- | --- | --- |
| P-01 | Sign in | Email plus two-factor code | Sign in |
| P-02 | Report queue | Reports sorted by severity then age; time waiting against the 4-hour and 48-hour targets; filters by reason, region, status | Open; Assign to me |
| P-03 | Report detail | Reported content in context (the message thread, profile or post), reporter and reported member summaries, past reports | Dismiss; Warn; Hide content; Mute; Suspend; Ban (by role); add a note |
| P-04 | Member view | Pets, Packs, verification status, reports made and received, action history | Act; Request ID record (senior only, logged) |
| P-05 | Appeals | Open appeals with the original action and who took it | Uphold; Reverse (must be a different staff member) |
| P-06 | Audit log | Every staff action and ID-record view, read-only, searchable | Export |
| P-07 | Staff and roles (admin) | Staff list, roles, last active | Invite; Change role; Remove |

Every action needs a reason picked from a list plus an optional note, and the member gets a plain-language notice.

## Mockups and review

Eleven key screens are mocked up in the Sunny Scrappy look on the [Derps v1 key screens canvas](https://claude.ai/artifact/3b98yBdmxtHMeiWgiZwaAY): S-01 Welcome, S-05 Add your pet, S-06 Verify ID, S-10 Packs home, S-12 Pack detail, S-14 Pack Walk, S-22 Deck, S-24 Match moment, S-31 Chat with a meetup card, S-40 Me, and P-02 the staff report queue. Tabs and main buttons link between screens in Play mode. Names, pets and numbers on them are sample content.

Screens not mocked up (find Packs, quiz, settings, inbox and the rest) follow the same components and are specified above.

**Brad's review checklist**

- [x] Packs home feels like the right front door
- [x] Pack Walk detail has what you'd need to show up
- [x] Deck card shows the right amount about each pet
- [x] Verification screen feels reassuring, not like a hurdle
- [x] Chat safety cues (blurred contact, tip banner) feel calm, not preachy
- [x] Report queue fits how you'd work reports at launch
- [x] Overall look matches the brand board
- [x] Approved for Claude Code to build

Brad approved the mockups on Dec 12, 2026. Screen work may start.
