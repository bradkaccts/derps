# Derps v1 architecture and data model

Dec 12, 2026 · @Brad Kerr

## Summary

Derps v1 is an Expo (React Native) app and a small staff web portal. Both run on one Supabase backend that Brad owns, in a single repository. The tested matching engine moves into a shared package and runs on the server, so no other member's location ever reaches a phone. The existing tables, chat, meetups and venue function are kept. New tables add Packs, Pack Walks, verification and moderation.

**Key decisions**

1. **One repo, three apps' worth of code:** the mobile app, the staff portal, and a shared engine and types package, next to the `supabase/` folder.
2. **The server owns matching and location:** the deck is built by a server function that returns distance bands only. Exact coordinates move to a private table that the app's API can't read.
3. **Supabase does the heavy lifting:** Postgres with PostGIS, sign-in, photo storage, realtime chat and edge functions. We add no other backend.
4. **One migration system:** Supabase CLI migrations only. The Drizzle folder is folded in and removed.
5. **Start fresh rather than copy data:** the Lovable Cloud database holds only test data, so the new project starts from a clean baseline schema.
6. **Vendors are thin and swappable:** ID verification, push, analytics and crash reporting each sit behind one small module.

The review also found a second leak beyond exact location: the `profiles` table lets any signed-in member read every member's phone number. Both leaks are fixed in the baseline schema.

## System overview

The app and the portal talk to one backend. Only the server holds secrets and talks to the ID vendor, push service and map data.

```mermaid
flowchart LR
  APP[Mobile app, Expo] --> SB[(Supabase: Postgres + PostGIS, Auth, Storage, Realtime, Edge Functions)]
  PORTAL[Staff portal, Vite + React] --> SB
  SB --> STRIPE[Stripe Identity]
  SB --> PUSH[Expo push]
  SB --> OSM[OpenStreetMap venues]
  APP -. anonymous events .-> PH[PostHog]
  APP -. crashes .-> SEN[Sentry]
```
All member data flows through Supabase; only the server talks to vendors.

The app sends usage and crash data straight to PostHog and Sentry, with no personal details beyond an anonymous member ID.

## Repository and tech stack

Everything lives in `bradkaccts/derps` as one pnpm workspace. The Lovable web app is preserved on a `legacy/lovable-web` branch and removed from `main`.

```
apps/
  mobile/        Expo app (Android first, iOS-ready)
  portal/        Trust and Safety web portal (Vite + React)
packages/
  engine/        matching engine, moved from src/lib/playdates (pure TypeScript, 77 tests)
  shared/        types generated from the database, design tokens, copy strings
supabase/
  migrations/    the only place schema changes live
  functions/     edge functions (Deno)
  tests/         database tests for security rules (pgTAP)
  seed.sql       local and staging seed data, never production
docs/            the spec, decision records, runbooks
CLAUDE.md        how Claude Code works in this repo
```

| Layer | Choice | Why |
| --- | --- | --- |
| Mobile framework | Expo, React Native, TypeScript, Expo Router | One codebase for Android and iOS; file-based navigation matches the screen map |
| Builds and releases | EAS Build, EAS Submit, EAS Update | Cloud Android builds without a Mac; over-the-air fixes for non-native changes |
| Data fetching | TanStack Query + supabase-js | Caching, retries and optimistic updates (already used in the current app) |
| Gestures and motion | Reanimated, Gesture Handler, expo-haptics | Smooth 60 fps swipe deck and celebrations |
| Device features | expo-camera, expo-image-picker, expo-location, expo-notifications, expo-image | Camera-first pet setup, coarse location, push, fast image loading |
| Maps (stretch) | MapLibre React Native | Reuses the existing MapLibre map style and venue data |
| UI components | Our own small library built from the design tokens | shadcn is web-only; a token-driven kit keeps every screen on brand |
| Portal | Vite, React, shadcn/ui | Reuses what the Lovable app already uses well, on desktop where it fits |
| Backend | Supabase: Postgres + PostGIS, Auth, Storage, Realtime, Edge Functions | Already in use and tested; one vendor to run |
| ID verification | A vendor SDK behind a `verification` module (decided: Stripe Identity) | Pay per check, no contract; swappable |
| Analytics and errors | PostHog and Sentry (open source, self-hostable) | Brad can read raw events and logs himself |

## Data model

The schema keeps all 12 existing tables, reworks 5 of them, and adds 20. Everything sits in the `public` schema behind row-level security, except location and verification records, which sit in a `private` schema the app's API can't reach.

**Existing tables**

| Table | Keep or change | What changes |
| --- | --- | --- |
| `profiles` | Change | Drop `phone` from what others can read; add `date_of_birth_verified_18`, `home_neighborhood_id`, `verified_at`; members see each other through a `public_profiles` view (first name, avatar, badge) |
| `user_roles` | Change | Roles become `member`, `viewer`, `moderator`, `senior_moderator`, `admin` |
| `pets` | Change | Remove `latitude` and `longitude` (moved to `private.pet_locations`); species limited to dog and cat; photos point to Storage paths |
| `pet_personalities` | Keep | Add the cat quiz version |
| `pet_preferences` | Change | Readable only by the owner and the server; other members never see someone's filters |
| `swipes`, `matches`, `match_messages` | Keep | As built and tested; messages gain an optional photo |
| `meetups` | Keep | Add check-in and status fields; feedback moves to its own table |
| `venues`, `venue_discovery_cells` | Keep | Add `region_id` |
| `user_state` | Change | UI preferences only; trust, reports and check-ins move to real tables |

**New tables**

| Area | Tables | Notes |
| --- | --- | --- |
| Regions | `regions`, `neighborhoods` | Ventura County first; a new county is a row, not a code change. Each region carries its color theme |
| Packs | `packs`, `pack_members`, `pack_messages`, `pack_photos` | Pack type (breed, species, vibe, neighbourhood), founding flag, region |
| Pack Walks | `pack_walks`, `pack_walk_rsvps` | Host, venue, time, cap, status; RSVP and check-in |
| Meetups | `meetup_checkins`, `meetup_feedback` | Private feedback that feeds the trust score |
| Safety | `blocks`, `reports`, `moderation_actions`, `appeals` | Reports point at any content type; actions need a reason; appeals reviewed by a different staff member |
| Verification | `private.verifications` | Vendor reference, status, verified date, 18+ flag; never the ID images |
| Location | `private.pet_locations` | Home point snapped to a roughly 500 m grid, PostGIS geography |
| Notifications | `push_tokens`, `notification_prefs` | Per-type switches and quiet hours |
| Audit | `audit_log` | Append-only; every staff action and every ID-record view. A small feature\_flags table sits beside it, so any feature can be switched off without a new build |

Photos live in Supabase Storage buckets (`pet-photos`, `pack-photos`, `chat-photos`), stripped of GPS data on upload, served through short-lived signed links.

## Location privacy

No member's exact location can leave the server, by design, and a test fails the build if one ever does.

**What's wrong today:** `pets` has `latitude` and `longitude` columns. Any signed-in user can select every column of every discoverable pet (migration `0002_tighten_derp_visibility.sql`), and the app computes distances on the phone. Anyone with the public API key and an account can pull every pet's home location.

**The fix:**

1. Coordinates move to `private.pet_locations`. The `private` schema isn't exposed through the API at all, so no row-level rule can be misconfigured to leak it.
2. The stored point is snapped to a grid of roughly 500 m, so even a database leak doesn't reveal a front door.
3. Phones send their location only to set or update a home area. They never receive anyone else's.
4. The deck is built on the server (see Server logic). It finds candidates with PostGIS and returns only a distance band ("under 1 mile", "1 to 3 miles", "3 to 5 miles", "5 to 10 miles", "10+ miles") and a neighbourhood name.
5. Pack Walks and meetups show the venue's location, which is public, never a member's.
6. Photo uploads have GPS and other EXIF data removed on the phone before upload, and again by the server.
7. **Guard tests:** a database test signs in as an ordinary member and confirms no query can return a coordinate. An API test scans every deck and profile response for latitude- and longitude-shaped fields. Both run on every pull request.

## Security

The database enforces every permission itself, so a bug in the app or the portal can't grant access the rules don't.

- **Sign-in:** Supabase Auth with Google and email one-time code on Android; Sign in with Apple joins with iOS. Lovable's auth package is removed. Sessions are stored in the phone's secure storage.
- **Age and terms:** the account is created only after the 18+ date-of-birth check and terms acceptance. Verification confirms the age again from the ID.
- **Row-level security on every table**, written default-deny. The rules follow one pattern: you can read what the product shows you and write only your own things. Pack content is readable by members of that Pack; chats only by their participants; blocked members disappear from each other everywhere.
- **Verification gate in the database:** inserting a message, Pack post, Pack Walk, RSVP or meetup proposal requires a verified profile, checked by a security rule, not just by the app.
- **Staff roles:** portal access depends on `user_roles`, checked by the database's `has_role()` function. Staff accounts require two-factor sign-in. Every staff action and ID-record view writes to `audit_log` inside the same transaction.
- **ID verification:** the vendor's SDK runs in the app; the vendor calls our `verification-webhook` edge function, which checks the vendor's signature and updates `private.verifications` and the profile badge. Derps never receives or stores ID images.
- **Rate limits:** likes, Boops, messages, Pack joins, reports and sign-up attempts are limited per account on the server.
- **Secrets:** the publishable key is the only key in the app. Service keys and vendor secrets live in Supabase and EAS secret stores, never in the repo. The `.env` file currently committed in the repo holds only publishable values, but it moves to `.env.example` and gets git-ignored.
- **Content safety:** the existing contact-detail blur and rehoming-intent detection move to the server so they apply to every client.
- **Account deletion:** deletes or anonymises personal data within 30 days, keeps the moderation record of serious bans (as the privacy policy will state), and asks the vendor to delete the verification record.

## Server logic

Simple reads and writes go straight from the app to the database under its security rules. Anything that needs other members' data, a secret, or a decision the client shouldn't make runs on the server.

| Piece | Kind | What it does |
| --- | --- | --- |
| `deck` | Edge function | Calls `find_candidates()` (PostGIS search, both-way hard filters, blocks and swipe history), then runs the shared engine to score, rank and diversify. Returns cards with distance bands only |
| `handle_swipe_reciprocity` | Database trigger (exists) | Creates a match on a mutual like |
| `suggested_packs` | Database function | Packs ranked by breed, species, vibe and neighbourhood fit for the active pet |
| `verification-session`, `verification-webhook` | Edge functions | Start a vendor check; receive and verify the result |
| `notify` | Edge function, fired by database webhooks | Sends Expo push for matches, messages, proposals, reminders and Pack Walk changes, respecting quiet hours and preferences |
| `reminders` | Scheduled job (pg\_cron) | Meetup and Pack Walk reminders 1 hour before; match expiry after 7 days |
| `moderate` | Database functions | Portal actions (warn, mute, suspend, ban, hide) with role checks and audit logging in one transaction |
| `message-safety` | Database trigger | Server-side contact blur and rehoming-intent flags on chat and Pack messages |
| `discover-venues` | Edge function (exists) | Caches OpenStreetMap venues per area |
| `delete-account`, `export-data` | Edge functions | Privacy rights |

**Realtime:** match chats, Pack chats and meetup cards use Supabase Realtime, filtered by the same security rules, so a member only receives rows they're allowed to read.

## Environments, migration and costs

**Environments**

| Environment | Where | Data | Who changes it |
| --- | --- | --- | --- |
| Local | Supabase CLI on the developer's machine or CI | Seed data | Claude Code, freely |
| Staging | Free hosted Supabase project; app builds on EAS's preview channel | Seed and test accounts | Claude Code applies migrations automatically when a pull request merges |
| Production | Supabase Pro from the beta onward; Play Store build | Real members | Migrations need Brad's approval in the release pull request; Claude Code never runs ad-hoc changes here |

**Moving off Lovable Cloud**

1. Squash the 6 Supabase and 4 Drizzle migrations into one baseline migration with the fixes in this doc.
2. Create Brad's staging project and apply the baseline; set up Google sign-in and Storage buckets.
3. Redeploy `discover-venues` and re-run the venue cache for Ventura County.
4. Keep the Lovable project untouched until the beta, as a reference, then retire it.

No member data is copied, because the current database holds test data only.

**Running costs (approximate, monthly unless noted)**

| Item | Now | From the beta |
| --- | --- | --- |
| Supabase | $0 (free plan) | $25 Pro for production; staging stays free |
| ID verification | Free tests (vendor test mode) | About $1.50 per verified member (Stripe Identity lists €1.25) |
| Google Play developer account | $25 one-time |  |
| Expo EAS | Free tier | Free tier, or a paid plan if build volume grows |
| PostHog, Sentry | Free tiers | Free tiers at Ventura scale |
| Apple Developer (iOS phase) |  | $99 a year |

## Decision records and open questions

Each decision becomes a one-page record in `docs/adr/` so Claude Code doesn't reopen it.

| ADR | Decision |
| --- | --- |
| 001 | Expo (React Native) for the app, Android first, cross-platform code |
| 002 | Supabase as the only backend; chosen over Neon for built-in sign-in, realtime, storage and security rules |
| 003 | One repo as a pnpm workspace: mobile, portal, engine, shared, supabase |
| 004 | Supabase CLI migrations only; Drizzle removed |
| 005 | Matching runs on the server; phones never receive other members' coordinates |
| 006 | Stripe Identity holds ID documents; Derps stores the result only |
| 007 | Fresh baseline schema; no data migrated from Lovable Cloud |
| 008 | Open-source, self-hostable analytics and crash reporting (PostHog, Sentry) |

**Open questions**

- [x] Verification vendor: Stripe Identity (decided). Brad sets up the Stripe sandbox; the first build story tests the Android flow against it.
- [x] Supabase region: US West (decided). Staging and production both run there, closest to Ventura County.
