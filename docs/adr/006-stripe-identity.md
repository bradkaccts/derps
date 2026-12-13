# ADR 006: Stripe Identity holds ID documents; Derps stores the result only

Status: Accepted (December 2026)

## Context

Brad wants members to know IDs are checked and on file in case of bad behaviour, without Derps holding sensitive documents. Stripe Identity is pay-per-check (about EUR 1.25, first 50 free) with no contract.

## Decision

Use Stripe Identity behind a small verification module. The verification-webhook function checks Stripe's signature and stores status, date, 18+ result and the Stripe reference in private.verifications. Verification is required before contacting anyone. Brad sets up the sandbox; keys live in Supabase secrets.

## Consequences

Senior moderators can request the vendor record for a serious incident; every request is audited. The selfie match is biometric data under California law, so consent is explicit.
