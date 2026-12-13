# ADR 002: Supabase as the only backend

Status: Accepted (December 2026)

## Context

The current app already runs on Supabase tables, chat and edge functions. Neon was evaluated: it has no built-in sign-in, storage or realtime, and its realtime is beta without row-level security.

## Decision

Use one Supabase project per environment (local CLI, free hosted staging, Pro production from the beta), in US West. Postgres + PostGIS, Auth, Storage, Realtime and Edge Functions. No other backend.

## Consequences

One vendor to run. Production costs $25/month from the beta.
