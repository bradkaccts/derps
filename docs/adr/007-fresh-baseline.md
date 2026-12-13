# ADR 007: Fresh baseline schema; no data migrated from Lovable Cloud

Status: Accepted (December 2026)

## Context

The Lovable Cloud database holds only test data.

## Decision

Squash the existing migrations into one baseline migration that includes the privacy and phone-number fixes. Start staging and production empty.

## Consequences

Keep the Lovable project untouched as a reference until the beta, then retire it.
