# ADR 003: One repo as a pnpm workspace

Status: Accepted (December 2026)

## Context

The mobile app, staff portal and server share the matching engine and database types.

## Decision

Use a single repo: apps/mobile, apps/portal, packages/engine, packages/shared, supabase/, docs/. The Lovable web app is preserved on the legacy/lovable-web branch.

## Consequences

Shared code changes are tested against every consumer in one pull request.
