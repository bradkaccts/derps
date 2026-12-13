# ADR 004: Supabase CLI migrations only

Status: Accepted (December 2026)

## Context

The repo has 6 Supabase migrations and 4 Drizzle migrations, which disagree.

## Decision

Supabase CLI migrations in supabase/migrations are the only schema source. Drizzle is removed. Migrations are forward-only and backward-compatible with the previous app version.

## Consequences

Rollback means a new forward migration, or a backup restore for data loss.
