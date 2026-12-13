# ADR 008: Open-source, self-hostable analytics and crash reporting

Status: Accepted (December 2026)

## Context

Brad wants to read logs and data himself and not be locked to one vendor.

## Decision

Use PostHog for product analytics and Sentry for crash reporting, both open source and self-hostable. Events carry an anonymous member ID only.

## Consequences

Both can be self-hosted or exported later without changing the app's analytics module.
