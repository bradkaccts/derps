# Decision records

One page per decision, so it isn't reopened. To change a decision, add a new ADR that supersedes the
old one and mark the old one "Superseded by ADR NNN". A new ADR that changes a vendor, cost or what
members see needs Brad's approval.

Template: Status, Context, Decision, Consequences.

- [ADR 001: Expo (React Native) for the app, Android first](001-expo-android-first.md)
- [ADR 002: Supabase as the only backend](002-supabase-only-backend.md)
- [ADR 003: One repo as a pnpm workspace](003-pnpm-workspace.md)
- [ADR 004: Supabase CLI migrations only](004-supabase-migrations-only.md)
- [ADR 005: Matching runs on the server; phones never receive other members' coordinates](005-server-side-matching.md)
- [ADR 006: Stripe Identity holds ID documents; Derps stores the result only](006-stripe-identity.md)
- [ADR 007: Fresh baseline schema; no data migrated from Lovable Cloud](007-fresh-baseline.md)
- [ADR 008: Open-source, self-hostable analytics and crash reporting](008-open-source-observability.md)
- [ADR 009: Brad designs the app screens in Lovable; Claude Code builds the backend behind them](009-lovable-designs-the-screens.md)
- [ADR 010: Lovable first, then plumbing, is the default way Derps is built](010-lovable-first-is-the-default.md)
