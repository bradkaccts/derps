---
name: new-migration
description: Add or change Derps database schema, security rules or database functions with a forward-only Supabase migration and its pgTAP tests. Use for any change under supabase/migrations.
---

# New Derps migration

1. Read `docs/spec/06-technical-spec.md` §1 to §4 for the tables and functions involved. If the change is not
   in the spec, update the spec in the same PR and say so in the technical notes.
2. `supabase migration new <short_name>`. Never edit a migration that has merged to `main`.
3. Write the failing tests first:
   - `supabase/tests/rls/<table>.test.sql` for each new or changed table (use the `rls-tester` agent).
   - `supabase/tests/functions/<function>.test.sql` for each function: happy path, each `DERPS_*` error,
     rate limit, and the verification gate where it applies.
   Run `supabase db reset && supabase test db` and confirm they fail for the right reason.
4. Write the migration:
   - `alter table … enable row level security` on every new table, with no permissive default policy.
   - Definer functions: `security definer`, `set search_path = ''`, check `auth.uid()` first, fully
     qualified names, raise `DERPS_*` codes from §6.
   - Staff actions write `audit_log` in the same function.
   - Forward-only and compatible with the previous app version: add columns nullable or with defaults;
     remove a column only a release after the app stops using it.
   - Never put coordinates in `public`. Location lives in `private.pet_locations`.
5. `supabase db reset && supabase test db` until green. Then
   `supabase gen types typescript --local > packages/shared/src/db.types.ts`.
6. Run the `security-reviewer` agent. A change that loosens a rule or touches `supabase/tests/privacy/`
   waits for Brad: label the PR `needs-brad`.
