# Derps v1 technical spec

Status: draft for Brad's review, 2026-12-22; revised 2026-12-23 (ADR 009: screens come from Lovable). Builds on the approved PRD, UX spec, architecture doc,
quality doc and backlog. Where this file and an ADR disagree, the ADR wins and this file is fixed.

This is the build-level detail Claude Code needs so that no story has to invent a schema, an API
shape, a route, a string or an event name. Each section says which backlog stories use it.

Contents

1. Conventions
2. Schema: enums and tables
3. Security rules (RLS) matrix
4. Database functions (RPC) contracts
5. Edge function contracts
6. Error codes
7. Rate limits
8. Feature flags
9. App routes (Expo Router)
10. Design tokens and component kit
11. Copy deck
12. Analytics event catalog
13. Environments, configuration and secrets
14. Seed data
15. Loading, empty, error and offline behaviour
16. Storage buckets
17. Scheduled jobs

---

## 1. Conventions

- **Names.** Tables are plural `snake_case`. Primary keys are `id uuid default gen_random_uuid()`.
  Foreign keys are `<thing>_id`. Every table has `created_at timestamptz not null default now()`;
  mutable tables also have `updated_at` maintained by the shared `set_updated_at()` trigger.
- **Owner column.** Member-owned rows carry `owner_id uuid references auth.users` (or `user_id` on tables
  kept from the old schema). RLS compares it to `auth.uid()`.
- **Soft hide, not delete.** Moderated content gets `hidden_at timestamptz` and `hidden_by uuid`. Hidden rows
  are invisible to members (RLS) and visible to staff.
- **Time.** Store UTC. Display in `America/Los_Angeles` unless the device says otherwise. Pack Walk and
  meetup times are entered in local time and stored as `timestamptz`.
- **Text limits** are `check` constraints, not just app validation: names 1–40, bios 0–300, messages 1–2000,
  report notes 0–1000.
- **Helper functions** (all `security definer`, `stable`, `search_path = ''`, in `public` unless noted):
  - `has_role(role app_role) returns boolean`: the caller holds that role or a higher one
    (`viewer < moderator < senior_moderator < admin`; `member` is everyone signed in).
  - `is_verified() returns boolean`: the caller's `profiles.verified_at is not null` and not suspended.
  - `is_blocked_between(a uuid, b uuid) returns boolean`: either direction.
  - `is_pack_member(pack uuid) returns boolean`.
  - `is_match_participant(match uuid, uid uuid) returns boolean` (exists today).
  - `is_restricted() returns boolean`: the caller is muted, suspended or banned (see `member_restrictions`).
- **Generated types.** `supabase gen types typescript --local > packages/shared/src/db.types.ts`. CI fails if
  the file is stale.

## 2. Schema: enums and tables

### Enums

| Enum | Values |
| --- | --- |
| `app_role` | `member`, `viewer`, `moderator`, `senior_moderator`, `admin` (migrated from `admin`, `moderator`, `user`) |
| `species` | `dog`, `cat` |
| `pet_sex` | `male`, `female` |
| `age_category` | `puppy_kitten`, `young`, `adult`, `senior` |
| `size_class` | `small`, `medium`, `large`, `giant` (dogs only; null for cats) |
| `swipe_direction` | `pass`, `like`, `boop` |
| `match_state` | `active`, `expired`, `unmatched`, `pals` |
| `meetup_state` | `proposed`, `accepted`, `declined`, `countered`, `cancelled`, `completed`, `no_show` |
| `pack_type` | `breed`, `species`, `vibe`, `neighborhood` |
| `pack_role` | `member`, `host` |
| `walk_state` | `scheduled`, `cancelled`, `completed` |
| `rsvp_state` | `going`, `not_going` |
| `verification_status` | `not_started`, `pending`, `verified`, `failed`, `needs_review` |
| `report_reason` | `harassment`, `unsafe_meetup`, `fake_profile`, `animal_welfare`, `selling_rehoming`, `other` |
| `report_target` | `profile`, `pet`, `match_message`, `pack_message`, `pack_photo`, `pack_walk`, `meetup` |
| `report_state` | `open`, `in_review`, `actioned`, `dismissed` |
| `report_severity` | `urgent`, `high`, `normal` (set by the server from reason and keywords) |
| `moderation_action_type` | `dismiss`, `warn`, `hide_content`, `mute`, `suspend`, `ban`, `restore` |
| `appeal_state` | `open`, `upheld`, `overturned` |
| `notification_type` | `match`, `message`, `meetup_proposal`, `meetup_reminder`, `pack_walk`, `pack_message` |
| `distance_band` | `under_1`, `1_3`, `3_5`, `5_10`, `10_plus` |

### Kept and reworked tables

**profiles** (one per auth user; created by the `handle_new_user` trigger only after the age gate, see `accept_terms`)

| Column | Type | Notes |
| --- | --- | --- |
| id | uuid pk → auth.users | |
| first_name | text not null | 1–40; shown to others |
| avatar_path | text | Storage path in `pet-photos/{owner_id}/avatar/…` |
| date_of_birth_verified_18 | boolean not null default false | From the age gate; confirmed again by ID |
| terms_accepted_at | timestamptz | Null means no account yet |
| terms_version | text | e.g. `2027-01` |
| home_neighborhood_id | uuid → neighborhoods | Name is shown; the point is private |
| region_id | uuid → regions | Drives the city theme |
| verified_at | timestamptz | Set only by the verification webhook |
| trust_score | integer not null default 50 | 0–100; server-only writes |
| active_pet_id | uuid → pets | The pet the deck uses |
| deleted_at | timestamptz | Delete-account grace period |

Phone and email are not stored here. Drop `phone`, `phone_verified_at`, `display_name`, `location`,
`verification_tier`. Others read members only through the **`public_profiles` view**: `id, first_name,
avatar_path, is_verified (verified_at is not null), neighborhood_name`.

**user_roles**: `id, user_id → auth.users, role app_role, granted_by uuid, created_at`; unique `(user_id, role)`.
Only admins write, through `grant_role()` / `revoke_role()`, audited.

**pets**

| Column | Type | Notes |
| --- | --- | --- |
| id | uuid pk | |
| owner_id | uuid → auth.users | renamed from `user_id` |
| name | text not null | 1–40 |
| species | species not null | |
| breed | text not null default '' | Free text with suggestions from `packages/shared/breeds.ts` |
| birth_year | smallint | Replaces free-text `age` |
| age_category | age_category not null | |
| sex | pet_sex not null | |
| size_class | size_class | Required for dogs |
| spayed_neutered | boolean | Used by the `intact_opt_out` filter |
| bio | text not null default '' | 0–300 |
| fun_fact | text not null default '' | 0–120 |
| photo_paths | text[] not null default '{}' | 1–6 photos, first is the cover |
| discoverable | boolean not null default true | Off hides the pet from decks |
| hidden_at, hidden_by | | Moderation |

Drop `latitude`, `longitude`, `location`, `vibes` (vibes come from the quiz), `health_verified`.

**pet_personalities** (keep): add `quiz_version` values `canine-v1` and `feline-v1`. Owner read/write; others
read the derived `traits` only through the deck and pet profile responses.

**pet_preferences** (change): owner-only read and write; the server reads it for `find_candidates`.
Columns kept: `max_travel_miles` (1–25, default 5), `preferred_meetup_types`, `availability_windows`,
`hard_filters` (JSON schema in `packages/engine/src/filters.ts`), `cross_species_opt_in`, `intact_opt_out`.

**swipes** (keep): `direction` becomes `swipe_direction`. Unique `(actor_pet_id, target_pet_id)`. Insert only
through `swipe()`; delete only through `undo_swipe()`.

**matches** (keep): `state` becomes `match_state`. Add `pals_at timestamptz`. `expires_at` = `matched_at + 7 days`
until the first reply from each side, then null.

**match_messages** (keep): add `photo_path text`, `blurred boolean not null default false`,
`share_contact_ok boolean`, `hidden_at`, `hidden_by`. `type` is `text`, `photo`, `meetup_card`, `system`.
Insert requires `is_verified()`, participant, not blocked, not restricted.

**meetups** (keep): `state` becomes `meetup_state`. Add `countered_from_id uuid → meetups`,
`responded_at`, `cancelled_by`. `venue_id` becomes `uuid → venues`. Remove `checkin_a_at`, `checkin_b_at`
(moved to `meetup_checkins`).

**venues** (keep): add `region_id → regions`. `lat`, `lng` stay: venues are public places.

**venue_discovery_cells** (keep). **user_state** (keep, UI preferences only).

### New tables

| Table | Columns (beyond id, created_at, updated_at) | Notes |
| --- | --- | --- |
| regions | slug text unique, name, theme text (`ventura`, `ojai`, `oxnard`, `thousand_oaks`, `camarillo`, `default`), timezone, launched boolean | Read by everyone |
| neighborhoods | region_id, name, slug, centroid geography(point) | Centroid is public (a neighbourhood, not a home). Read by everyone |
| packs | region_id, name 1–40, slug, type pack_type, description 0–300, cover_path, founding boolean, created_by, member_count int (trigger-maintained), last_activity_at, hidden_at, hidden_by | Read by everyone, including signed out |
| pack_members | pack_id, user_id, pet_id, role pack_role default member, joined_at; unique (pack_id, user_id) | Joining needs sign-in, not verification |
| pack_messages | pack_id, sender_id, body 1–2000, photo_path, blurred, hidden_at, hidden_by | Read by Pack members; insert needs verified |
| pack_photos | pack_id, uploader_id, photo_path, caption 0–140, hidden_at, hidden_by | Read by Pack members; insert needs verified |
| pack_walks | pack_id, host_id, venue_id, starts_at, duration_minutes 15–240, cap 2–30, notes 0–300, state walk_state, rsvp_count | Read by Pack members; insert needs verified and Pack member |
| pack_walk_rsvps | walk_id, user_id, pet_id, state rsvp_state, checked_in_at; unique (walk_id, user_id) | Insert needs verified; cap enforced in `rsvp_walk()` |
| meetup_checkins | meetup_id, user_id, checked_in_at; unique (meetup_id, user_id) | |
| meetup_feedback | meetup_id, from_user_id, about_user_id, went_well boolean, felt_safe boolean, would_meet_again boolean, note 0–500 | Private: writer can insert once; nobody reads except the server and senior staff |
| blocks | blocker_id, blocked_id; unique pair | Blocker reads own rows; blocked never sees them |
| reports | reporter_id, target_type report_target, target_id uuid, target_owner_id, reason report_reason, note, screenshot_paths text[], severity, state, assigned_to | Reporter reads own (state only); staff read all |
| moderation_actions | report_id nullable, target_user_id, target_type, target_id, action moderation_action_type, reason text not null, duration_hours, actor_id, expires_at | Insert only through `moderate()`; never updated |
| member_restrictions | user_id, kind (`mute`, `suspend`, `ban`), action_id, starts_at, ends_at | Drives `is_restricted()` |
| appeals | action_id unique, appellant_id, body 1–1000, state appeal_state, reviewer_id, decided_at, decision_note | Reviewer must differ from `moderation_actions.actor_id` (check in `decide_appeal()`) |
| push_tokens | user_id, expo_token unique, platform, last_seen_at | Owner only |
| notification_prefs | user_id pk, enabled jsonb (one boolean per `notification_type`), quiet_start time, quiet_end time, timezone | Owner only |
| audit_log | actor_id, actor_role, action text, target_type, target_id, details jsonb, at timestamptz | Insert only from definer functions; no update or delete for anyone (revoke + trigger) |
| feature_flags | key text pk, enabled boolean, description, updated_by | Read by everyone; admins write through `set_flag()`, audited |
| rate_limit_events | user_id, bucket text, at timestamptz | Server only; pruned daily |
| rate_limits | bucket text pk, max int, window interval | Read by server only; admins change through `set_rate_limit()`, audited |
| private.pet_locations | pet_id pk, owner_id, point geography(point, 4326) snapped to ~500 m, neighborhood_id, updated_at | `private` schema, not exposed by the API |
| private.verifications | user_id pk, vendor text default `stripe_identity`, vendor_ref text, status verification_status, verified_at, is_18_plus boolean, last_event_at | No images, no document numbers, no names from the ID |

Indexes: every foreign key; `swipes (actor_pet_id, created_at)`; `matches (user_a_id)`, `(user_b_id)`;
`match_messages (match_id, sent_at desc)`; `pack_messages (pack_id, created_at desc)`;
`private.pet_locations using gist (point)`; `reports (state, severity, created_at)`.

## 3. Security rules (RLS) matrix

Every table has RLS on with no default policy (deny). The pgTAP suite in `supabase/tests/rls/` has one file
per table and asserts every cell of this matrix for each of the eight test identities in the seed
(signed out, member, other member, blocked member, viewer, moderator, senior moderator, admin).

Key: **R** read, **I** insert, **U** update, **D** delete, **own** = rows where the caller is the owner,
**—** = nothing. Staff columns are cumulative upward. Writes by staff go through definer functions, never
direct table writes.

| Table | Signed out | Member (own and visible) | Blocked pair | Viewer | Moderator | Senior mod | Admin |
| --- | --- | --- | --- | --- | --- | --- | --- |
| profiles | — | R/U own (not `verified_at`, `trust_score`) | — | R | R | R | R |
| public_profiles (view) | — | R (not blocked, not deleted) | — | R | R | R | R |
| user_roles | — | R own | — | R own | R own | R own | R all; write via `grant_role()` |
| pets | — (guests browse Packs, not pets) | R visible; I/U/D own | hidden from each other | R incl. hidden | R | R | R |
| pet_personalities, pet_preferences | — | R/I/U own | — | R | R | R | R |
| swipes | — | R own; I/D via functions | — | R | R | R | R |
| matches | — | R participant | — | R | R | R | R |
| match_messages | — | R participant; I verified, not blocked, not restricted | — | R | R | R | R |
| meetups, meetup_checkins | — | R participant; I/U via functions, verified | — | R | R | R | R |
| meetup_feedback | — | I once own; never R | — | — | — | R | R |
| regions, neighborhoods, feature_flags | R | R | R | R | R | R | R; write via functions |
| packs | R not hidden | R | R | R incl. hidden | R | R | R; create founding via `admin_upsert_pack()` |
| pack_members | — | R same Pack; I/D own (join, leave) | R (names hidden by `public_profiles`) | R | R | R | R |
| pack_messages, pack_photos | — | R Pack member, not hidden, not from a blocked member; I verified Pack member | filtered out | R incl. hidden | R | R | R |
| pack_walks, pack_walk_rsvps | — | R Pack member; I verified; U/D own (host cancels) | filtered out | R | R | R | R |
| blocks | — | R/I/D own as blocker | blocked sees nothing | R | R | R | R |
| reports | — | I own; R own (state only) | — | R | R; U assign/state via `moderate()` | R | R |
| moderation_actions, member_restrictions | — | R own (to see why and appeal) | — | R | R; I via `moderate()` (not ban) | R; I incl. ban | R |
| appeals | — | I once per action, own; R own | — | R | R | R; decide via `decide_appeal()` | R |
| push_tokens, notification_prefs | — | R/I/U/D own | — | — | — | — | — |
| audit_log | — | — | — | — | R | R | R (no U/D for anyone, including admin) |
| rate_limit_events | — | — | — | — | — | — | — (server only) |
| private.* | not exposed | not exposed | | not exposed (portal reads verification status through `staff_member_view()`; senior mod reads `vendor_ref` through `staff_verification_record()`, which audits the view) | | | |

Rules that cut across tables:

- **Blocks** hide both members from each other in every member-facing read (`not is_blocked_between(...)`
  in each policy). Staff still see everything.
- **Verification gate**: `is_verified()` is in the `with check` of every insert on `match_messages`,
  `pack_messages`, `pack_photos`, `pack_walks`, `pack_walk_rsvps`, `meetups`.
- **Restrictions**: muted members can read but not insert messages or photos; suspended and banned members
  read nothing but their own profile, restrictions and appeals.
- **Privacy guard** (`supabase/tests/privacy/`): as a member, call every table, view and RPC that a member can
  reach and assert that no column has type `geography`, `geometry`, or a name matching
  `lat|lng|latitude|longitude|point|coord`, and that no numeric value in any JSON response falls in the
  Ventura County lat/lng boxes. Never skipped, never weakened (CLAUDE.md).

## 4. Database functions (RPC) contracts

Called with `supabase.rpc(name, args)`. All are `security definer`, check `auth.uid()` first, raise
`DERPS_*` errors (section 6), and are rate limited where marked. Typed wrappers live in
`apps/mobile/src/api/` and `apps/portal/src/api/`; never call `.rpc` from a screen.

| Function | Args | Returns | Rules | Story |
| --- | --- | --- | --- | --- |
| `accept_terms` | `birth_date date, terms_version text, first_name text` | `profiles` row | Rejects under 18 with `DERPS_UNDER_18`; birth date is not stored, only the 18+ boolean | GS-3 |
| `set_home_area` | `lat float8, lng float8, pet_id uuid null` | `{ neighborhood_name, region_slug, theme }` | Snaps to ~500 m grid, writes `private.pet_locations` for each of the caller's pets, sets `home_neighborhood_id`, `region_id`. Never echoes the point | GS-5 |
| `suggested_packs` | `pet_id uuid null, limit int default 20` | `setof { pack, reason_key, member_count, last_activity_at }` | Works signed out with `region_slug` instead of pet | PK-2 |
| `join_pack` / `leave_pack` | `pack_id uuid, pet_id uuid null` | `pack_members` row / void | Rate limited `pack_join` | PK-3 |
| `rsvp_walk` | `walk_id uuid, state rsvp_state, pet_id uuid` | `{ rsvp, rsvp_count }` | Verified; enforces cap with `DERPS_WALK_FULL` | PK-6 |
| `check_in_walk` | `walk_id uuid` | `pack_walk_rsvps` | Within 30 min of start to end | PK-6 |
| `swipe` | `actor_pet_id, target_pet_id, direction, score_at_impression int, model_version text` | `{ match_id uuid null }` | One Boop per pet per local day (`DERPS_BOOP_USED`); rate limited `like` | DD-C |
| `undo_swipe` | `actor_pet_id` | `{ undone_target_pet_id }` | Last swipe only, within 10 minutes, not if it made a match | DD-C |
| `unmatch` | `match_id` | void | Either side; sets `unmatched` | DD-E |
| `agree_share_contact` | `match_id` | `{ both_agreed boolean }` | Unblurs future messages once both agree | DD-E |
| `propose_meetup` | `match_id, venue_id, starts_at, duration_minutes` | `meetups` row | Verified; starts at least 1 hour ahead | MT-1 |
| `respond_meetup` | `meetup_id, response ('accept'|'decline'|'counter'), counter jsonb null` | `meetups` row | Only the other participant | MT-1 |
| `cancel_meetup` | `meetup_id` | `meetups` row | Either side | MT-2 |
| `check_in_meetup` | `meetup_id` | `{ both_checked_in }` | Window: 30 min before to 2 h after | MT-2 |
| `submit_feedback` | `meetup_id, went_well, felt_safe, would_meet_again, note` | void | Once per side; recomputes `trust_score` server-side; 2nd completed meetup sets match to `pals` | MT-3 |
| `block_member` / `unblock_member` | `user_id` | void | Also unmatches and removes from shared Pack Walk RSVPs | TS-A |
| `report_content` | `target_type, target_id, reason, note, screenshot_paths` | `{ report_id }` | Rate limited `report`; sets severity; urgent fires `notify` to Brad's staff push | TS-A |
| `appeal_action` | `action_id, body` | `appeals` row | Once per action | TS-F |
| `moderate` | `report_id null, target_user_id, target_type, target_id, action, reason, duration_hours` | `moderation_actions` row | Role check per action (suspend over 7 days and ban need senior); writes `member_restrictions`, hides content, writes `audit_log` in the same transaction | TS-E |
| `decide_appeal` | `appeal_id, decision, note` | `appeals` row | Senior mod, not the original actor; audited | TS-F |
| `staff_member_view` | `user_id` | jsonb (profile, pets, Packs, reports made and received, actions, verification status) | Viewer and up; audited | TS-D |
| `staff_verification_record` | `user_id` | `{ status, verified_at, is_18_plus, vendor_ref }` | Senior mod and up; audited as an ID-record view | TS-D |
| `grant_role` / `revoke_role` / `set_flag` / `set_rate_limit` / `admin_upsert_pack` / `admin_upsert_region` | as named | row | Admin; audited | TS-H, PK-1 |
| `find_candidates` | `pet_id, limit int` | internal rows | Not exposed to members (`revoke execute ... from authenticated`); called by the `deck` function with the service role | DD-B |

## 5. Edge function contracts

Deno, in `supabase/functions/<name>/index.ts`, with a `test.ts` beside each. JSON in and out. Every function
verifies the caller's JWT unless marked public, and returns errors as
`{ "error": { "code": "DERPS_…", "message": "<copy key>" } }` with the right HTTP status.

**`deck`** · DD-B · `POST`
- Request: `{ "pet_id": uuid, "limit": 1..30 (default 20), "cursor": string|null }`
- Response: `{ "cards": DeckCard[], "next_cursor": string|null, "model_version": string, "empty_reason": null|"no_pets_nearby"|"filters_too_tight"|"quiz_needed" }`
- `DeckCard`: `{ pet_id, name, species, breed, age_category, size_class, photo_urls (signed, 1 h), vibe_card: { title, traits[] }, reasons: string[] (max 3, copy keys plus params), distance_band, neighborhood_name, owner: { first_name, is_verified } }`
- Never contains coordinates, exact distance, owner ID or other pets' preferences. The privacy guard API test
  scans this response.

**`verification-session`** · GS-6 · `POST`
- Request: `{}`. Response: `{ "verification_session_id", "ephemeral_key_secret" }` for the Stripe Identity
  React Native SDK. Creates or reuses a Stripe VerificationSession with `metadata.user_id`. Sets
  `private.verifications.status = pending`.

**`verification-webhook`** · GS-6 · public, Stripe signature required
- Handles `identity.verification_session.verified`, `.requires_input`, `.canceled`. Verifies the
  `Stripe-Signature` header with `STRIPE_IDENTITY_WEBHOOK_SECRET`; rejects anything else with 400.
  Reads `verified_outputs.dob` only to compute `is_18_plus`, then discards it. Sets `profiles.verified_at`
  when verified and 18+. Idempotent on event ID.

**`notify`** · MT-4 · called by database webhooks (service role)
- Request: `{ "type": notification_type, "record": {…} }`. Looks up recipients, removes blocked and
  muted-for-type recipients, respects quiet hours (holds until the end, except meetup reminders), sends
  through Expo Push, prunes tokens that return `DeviceNotRegistered`. Payload carries a deep link path
  (section 9) and copy keys, never message bodies from blocked members.

**`delete-account`** · GS-7 · `POST` · `{ "confirm": "DELETE" }` → `{ "scheduled_for": date }`
- Sets `deleted_at`, hides pets, removes from decks immediately, schedules hard delete in 30 days
  (cron), asks Stripe to redact the VerificationSession, keeps serious moderation records as the privacy
  policy states.

**`export-data`** · GS-7 · `POST` → `{ "download_url" }` (signed, 24 h) to a JSON file of the member's own data.

**`discover-venues`** (exists) · MT-1 · keep; add `region_id` and rate limit per cell.

**`strip-exif`** · GS-4, PK-5, DD-E · Storage webhook on upload; re-encodes the image without metadata and
rejects files over 10 MB or not JPEG, PNG, WebP or HEIC.

## 6. Error codes

Raised by database functions as `raise exception using errcode = 'P0001', message = 'DERPS_…'` and mapped
in `packages/shared/src/errors.ts` to a copy key and a retry hint.

| Code | When | Copy key | Retry? |
| --- | --- | --- | --- |
| DERPS_NOT_SIGNED_IN | No session | `errors.signIn` | Sign in |
| DERPS_UNDER_18 | Age gate | `s04.under18` | No |
| DERPS_NOT_VERIFIED | Gate on contact actions | `s06.gateBody` | Verify |
| DERPS_RESTRICTED | Muted, suspended, banned | `errors.restricted` | No |
| DERPS_BLOCKED | Target blocked either way | `errors.unavailable` | No |
| DERPS_RATE_LIMITED | Section 7 | `errors.slowDown` | Later |
| DERPS_BOOP_USED | Second Boop today | `s22.boopUsed` | Tomorrow |
| DERPS_WALK_FULL | RSVP over cap | `s14.full` | No |
| DERPS_NOT_FOUND | Row missing or not visible | `errors.notFound` | No |
| DERPS_INVALID | Check constraint or bad input | `errors.invalid` | Fix input |
| DERPS_CONFLICT | Already done (double submit) | none, treated as success | No |
| DERPS_FEATURE_OFF | Flag off | `errors.featureOff` | No |

## 7. Rate limits

Enforced in `private.check_rate_limit(bucket, max, window)` inside each function. Numbers are starting
values in the `rate_limits` table so they change without a release.

| Bucket | Limit |
| --- | --- |
| like | 100 likes per pet per day |
| boop | 1 per pet per local day |
| message | 30 per minute, 500 per day per member |
| pack_join | 20 per day |
| report | 10 per day |
| sign_up | 5 email codes per address per hour (Supabase Auth setting) |
| meetup_proposal | 10 per day |

## 8. Feature flags

Rows seeded in every environment; the app reads them at start and every 15 minutes (cached offline).

| Key | Default | Turns off |
| --- | --- | --- |
| `derpdates` | on | Derpdates tab shows a calm "taking a short break" state |
| `boop` | on | Boop button |
| `pack_chat` | on | Pack chat composer |
| `pack_photos` | on | Photo wall uploads |
| `pack_walks` | on | Plan a Pack Walk |
| `meetups` | on | Propose a meetup |
| `chat_photos` | on | Photo button in chats |
| `places_map` | off | S-43 (stretch) |
| `adoption` | off | Never on in v1 |
| `new_signups` | on | Sign-in sheet says sign-ups are paused |

## 9. App routes (Expo Router)

`apps/mobile/app/`. Deep links use the `derps://` scheme and `https://derps.app/` app links. Gates are
route guards in `_layout.tsx` files, not per-screen checks.

| Route | Screen | Guard |
| --- | --- | --- |
| `(onboarding)/welcome` | S-01 | First open only |
| `(onboarding)/location` | S-02 | |
| `(tabs)/_layout` | Tab bar: Packs, Derpdates, Messages, Me | |
| `(tabs)/packs/index` | S-10 | |
| `(tabs)/packs/find` | S-11 | |
| `(tabs)/packs/[packId]/index` | S-12 | |
| `(tabs)/packs/[packId]/chat` | S-13 | Pack member |
| `(tabs)/packs/[packId]/walks/new` | S-15 | Verified, Pack member |
| `(tabs)/packs/[packId]/walks/[walkId]` | S-14 | Pack member |
| `(tabs)/derpdates/index` | S-22 | Signed in, pet, quiz done (else redirects to quiz) |
| `(tabs)/derpdates/quiz` | S-20 | Signed in, pet |
| `(tabs)/derpdates/vibe-card` | S-21 | |
| `(tabs)/derpdates/pet/[petId]` | S-23 | |
| `(tabs)/derpdates/filters` | S-25 (sheet) | |
| `(tabs)/messages/index` | S-30 | Signed in |
| `(tabs)/messages/[matchId]/index` | S-31 | Participant |
| `(tabs)/messages/[matchId]/propose` | S-32 (sheet) | Verified |
| `(tabs)/messages/meetup/[meetupId]` | S-33 | Participant |
| `(tabs)/me/index` | S-40 | Signed in |
| `(tabs)/me/pets/new`, `(tabs)/me/pets/[petId]/edit` | S-05 | Signed in |
| `(tabs)/me/settings` | S-41 | Signed in |
| `(tabs)/me/safety` | S-42 | |
| `(modals)/sign-in` | S-03 | Opened by any member-only action |
| `(modals)/age-terms` | S-04 | After first sign-in |
| `(modals)/verify` | S-06 | Opened by any contact action |
| `(modals)/match/[matchId]` | S-24 | |
| `(modals)/report` | Report sheet (TS-A) | Signed in |
| `places/index` | S-43 | Flag `places_map` |

Notification deep links: match → `/(modals)/match/{id}`; message → `/messages/{matchId}`;
meetup → `/messages/meetup/{id}`; Pack Walk → `/packs/{packId}/walks/{walkId}`.

## 10. Design tokens and component kit

**Source.** The screens are designed in Lovable and imported at handoff (ADR 009). H-1 records
Lovable's navigation and styling approach; if it is not Expo Router or uses a styling library, this
section and §9 are updated to match rather than rewriting the screens.

**Tokens** live in `packages/shared/src/tokens.ts` (or the styling library's theme, generated from it), pulled from the imported screens in H-2 and checked against the table in `docs/design/README.md`
(colours, type scale, spacing 4-point grid, radii, elevation, motion durations). City themes are token
overrides keyed by `regions.theme`. A Jest test computes WCAG contrast for every text and background pair
used by the kit, on every theme, and fails below AA.

**Fonts**: Bagel Fat One (display) and DM Sans (body), bundled with `expo-font`; both are OFL licensed.

**Component kit** in `apps/mobile/src/ui/`, each with a story in a dev-only `/(dev)/kit` route and a Jest
snapshot plus accessibility test (label, role, 48 dp target, scales to 200%):

`Button` (primary, secondary, ghost, danger; loading state), `IconButton`, `Card`, `PetCard` (deck),
`PackCard`, `WalkCard`, `MeetupCard`, `Chip` and `ChipGroup`, `TextField`, `TextArea`, `DateTimeField`,
`Sheet`, `Dialog`, `Toast`, `Banner` (offline, info, safety), `Avatar`, `VerifiedBadge`, `DistanceBand`,
`ReasonList`, `VibeCard`, `TabBar`, `Header`, `EmptyState` (with mascot), `ErrorState`, `Skeleton`,
`PhotoPicker`, `PhotoGrid`, `ChatBubble`, `Composer`, `Mascot` (renders the 10 approved poses from
`docs/design/brand/mascot/`), `Celebration` (falling treats, respects reduced motion).

Rule: screens use only kit components and tokens. A lint rule blocks raw hex colours and raw
`StyleSheet` font sizes outside `src/ui/`.

## 11. Copy deck

All member-facing strings live in `packages/shared/src/copy/en.ts`, keyed by screen ID then element, for
example `s22.boopUsed`, `s06.gateTitle`, `errors.slowDown`. H-2 seeds the file by extracting every string
from the imported Lovable screens. The lint rule `no-raw-text` blocks literal strings in
JSX outside the dev kit route.

- Changing a string's wording without changing its meaning (typo, tighter phrasing that follows the voice) is
  a normal change.
- Changing a string's meaning, or adding a new member-facing string not in the Lovable baseline, waits for Brad.
- Safety strings (`s06.*`, `s42.*`, `report.*`, `errors.restricted`) use the calmer voice and are reviewed by
  the security reviewer agent as well.

## 12. Analytics event catalog

Sent through `apps/mobile/src/lib/analytics.ts` (the only module that imports PostHog). The distinct ID is a
random UUID stored on the device and mapped to the member on the server, never the auth ID, email or name.
No free text, no coordinates, no pet names. Events not in this table fail a unit test.

| Event | Properties | Story | Used for |
| --- | --- | --- | --- |
| app_opened | cold_start bool | F-6 | Activity |
| onboarding_step_viewed | step (`welcome`, `location`, `sign_in`, `age_terms`, `add_pet`, `verify`) | GS-1..6 | Onboarding funnel |
| sign_in_completed | method (`google`, `email`) | GS-2 | Funnel |
| pet_added | species, photo_count | GS-4 | Funnel |
| home_area_set | region_slug | GS-5 | Coverage |
| verification_started / verification_result | result (`verified`, `failed`, `needs_review`) | GS-6 | Verify rate |
| pack_viewed / pack_joined / pack_left | pack_type, founding bool, source (`suggested`, `search`, `link`) | PK-2, PK-3 | Pack join rate |
| pack_message_sent | has_photo | PK-4 | Pack activity |
| walk_created / walk_rsvp / walk_checked_in | | PK-6 | Walk attendance |
| quiz_completed | species, quiz_version | DD-A | Deck unlock |
| deck_card_viewed | position, distance_band, model_version | DD-B | Ranking quality |
| swipe | direction, position, model_version | DD-C | Like rate |
| deck_empty | empty_reason | DD-B | Thin markets |
| match_created | source (`like`, `boop`) | DD-D | Match rate |
| first_message_sent | hours_since_match | DD-E | Say-hi rate |
| meetup_proposed / meetup_responded / meetup_checked_in | response | MT-1, MT-2 | Meetup rate (north star) |
| feedback_submitted | went_well, felt_safe | MT-3 | Safety |
| report_submitted | target_type, reason | TS-A | Safety |
| block_member | | TS-A | Safety |
| notification_opened | type | MT-4 | Re-engagement |

Sentry: errors and crashes only, with the same anonymous ID, `sendDefaultPii: false`, and a `beforeSend`
that drops request bodies and breadcrumbs containing message text.

## 13. Environments, configuration and secrets

| Name | Where it lives | Who can see it | Used by |
| --- | --- | --- | --- |
| `EXPO_PUBLIC_SUPABASE_URL` | `.env.local` (git-ignored), EAS env per profile | Public | App |
| `EXPO_PUBLIC_SUPABASE_PUBLISHABLE_KEY` | same | Public | App |
| `EXPO_PUBLIC_POSTHOG_KEY`, `EXPO_PUBLIC_POSTHOG_HOST` | same | Public | App |
| `EXPO_PUBLIC_SENTRY_DSN` | same | Public | App |
| `EXPO_PUBLIC_STRIPE_PUBLISHABLE_KEY` | same | Public | App (Identity SDK) |
| `EXPO_PUBLIC_APP_ENV` | EAS profile | Public | `development`, `preview`, `production` |
| `VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY` | portal `.env.local`, hosting env | Public | Portal |
| `STRIPE_SECRET_KEY` | Supabase function secrets (per project) | Brad, Supabase | `verification-session`, `delete-account` |
| `STRIPE_IDENTITY_WEBHOOK_SECRET` | Supabase function secrets | Brad, Supabase | `verification-webhook` |
| `EXPO_ACCESS_TOKEN` | Supabase function secrets, GitHub Actions secret | Brad | `notify`, CI builds |
| `SENTRY_AUTH_TOKEN` | EAS secret | Brad | Source map upload |
| `SUPABASE_ACCESS_TOKEN`, `STAGING_PROJECT_REF`, `STAGING_DB_PASSWORD` | GitHub Actions environment `staging` | Brad | Deploy on merge |
| `PRODUCTION_PROJECT_REF`, `PRODUCTION_DB_PASSWORD` | GitHub Actions environment `production`, **required reviewer: Brad** | Brad | Release PR only |
| Google OAuth client ID and secret | Supabase Auth settings (dashboard) | Brad | Sign-in |
| Play service account JSON | EAS secret | Brad | `eas submit` |

`.env.example` lists every public name with placeholder values. The service role key is never in any `.env`
file; edge functions receive it from the platform. Claude Code never asks for, prints or stores a secret
value; Brad pastes secrets into the dashboards himself (see the plan's to-do list).

EAS build profiles: `development` (dev client, local or staging), `preview` (staging, Play internal testing,
channel `preview`), `production` (production, channel `production`).

## 14. Seed data

`supabase/seed.sql` loads in local and staging only. The production deploy job never runs it, and a check in
the release workflow fails if the production database contains any profile whose email ends in
`@derps.test`.

| What | Detail |
| --- | --- |
| Regions | Ventura County with the five city themes as neighbourhood groups; one `default` |
| Neighbourhoods | About 25 across Ventura, Ojai, Oxnard, Thousand Oaks, Camarillo, with public centroids |
| Test identities | Fixed UUIDs and emails `signed-out` (none), `member@derps.test`, `other@derps.test`, `blocked@derps.test`, `viewer@derps.test`, `mod@derps.test`, `senior@derps.test`, `admin@derps.test`; all verified except `unverified@derps.test` |
| Pets | The shared cast of 10: 7 dogs, 3 cats, spread across the five cities, each with 2 photos from `supabase/seed/photos/` and a completed quiz |
| Packs | 2 founding Packs (Ventura Beach Dogs, Ojai Cat Club) plus one per city theme for staging |
| Activity | 1 pending match, 1 active match with 5 messages, 1 proposed meetup, 1 Pack Walk next Saturday, 1 open report per severity |
| Flags and limits | Every row from sections 7 and 8 |

Fixed UUIDs live in `packages/shared/src/testIds.ts` so pgTAP, Jest and Maestro tests share them.

## 15. Loading, empty, error and offline behaviour

- **Data layer.** TanStack Query for every server read, with query keys in `apps/mobile/src/api/keys.ts`.
  Cache persisted to MMKV so the last Packs, chats and deck render offline.
- **Loading.** Skeletons shaped like the content, never a full-screen spinner after the first paint. Show
  them only after 300 ms.
- **Empty.** Each screen's empty state is the Lovable baseline's (mascot pose plus copy key `sNN.empty*`).
- **Error.** `ErrorState` with the mapped copy key and a retry button. Never show raw error text. Every
  unexpected error goes to Sentry.
- **Offline.** `@react-native-community/netinfo` drives a `Banner` ("You're offline. We'll catch up when
  you're back."). Reads come from cache. Writes:
  - Messages and Pack messages go to an outbox (MMKV), shown as "sending", retried in order on reconnect,
    idempotent by a client-generated UUID.
  - Swipes are queued and replayed; a queued like that becomes a match shows the match moment on reconnect.
  - Everything else (join, RSVP, propose, report, verify) is disabled offline with the banner explaining why.
- **Realtime.** Subscribe per open chat or Pack; on reconnect, refetch the last 50 messages, then resubscribe.

## 16. Storage buckets

| Bucket | Path | Read | Write |
| --- | --- | --- | --- |
| `pet-photos` | `{owner_id}/{pet_id}/{uuid}.jpg` | Signed URL from server responses, or owner | Owner |
| `pack-photos` | `{pack_id}/{uuid}.jpg` | Pack members (policy uses `is_pack_member`) | Verified Pack member |
| `chat-photos` | `{match_id}/{uuid}.jpg` | Participants | Verified participant |
| `report-screenshots` | `{report_id}/{uuid}.jpg` | Staff | Reporter |
| `exports` | `{user_id}/{uuid}.json` | Owner, signed 24 h | Server |

All buckets are private. The app strips EXIF before upload (`expo-image-manipulator` re-encode) and
`strip-exif` does it again on the server.

## 17. Scheduled jobs (pg_cron)

| Job | Schedule | Does |
| --- | --- | --- |
| `expire_matches` | every 15 min | Sets `expired` where `expires_at < now()` and no reply |
| `reminders` | every 5 min | Meetups and Pack Walks starting in 55 to 60 min → `notify` |
| `complete_meetups` | hourly | `accepted` meetups 3 h past start become `completed` or `no_show`; prompt feedback |
| `lift_restrictions` | every 15 min | Ends expired mutes and suspensions |
| `purge_deleted_accounts` | daily 03:00 PT | Hard-deletes accounts past 30 days |
| `prune_rate_limits` | daily | Deletes `rate_limit_events` older than 2 days |
