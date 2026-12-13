# ADR 001: Expo (React Native) for the app, Android first

Status: Accepted (December 2026)

## Context

Brad uses Android and wants to test personally. Expo builds Android and iOS from one TypeScript codebase, and EAS builds Android in the cloud without a Mac.

## Decision

Build the app with Expo, React Native, TypeScript and Expo Router. Release Android first. All code stays cross-platform; no Android-only library without a new ADR. iOS ships about 4 weeks after Android is stable in production.

## Consequences

CI also makes an iOS simulator build so iOS never quietly breaks. Sign in with Apple, an Apple Developer account and App Store review wait for the iOS phase.
