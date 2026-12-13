# ADR 005: Matching runs on the server; phones never receive other members' coordinates

Status: Accepted (December 2026)

## Context

Today any signed-in user can read every pet's latitude and longitude, and the phone computes distances.

## Decision

Coordinates move to private.pet_locations (not exposed through the API), snapped to ~500 m. The deck edge function finds candidates with PostGIS, runs the shared engine, and returns distance bands and neighbourhood names only. Privacy guard tests run on every pull request.

## Consequences

The engine package must stay runnable in Deno as well as Node.
