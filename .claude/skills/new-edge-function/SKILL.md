---
name: new-edge-function
description: Add or change a Derps Supabase edge function to match its contract in the technical spec, with Deno tests. Use for any work under supabase/functions.
---

# New Derps edge function

1. Read the function's contract in `docs/spec/06-technical-spec.md` §5, the error codes in §6 and rate limits
   in §7. If the contract changes, update the spec in the same PR.
2. Create `supabase/functions/<name>/index.ts` and `test.ts`. Shared code goes in
   `supabase/functions/_shared/` (auth, errors, CORS, rate limit, the vendor module).
3. Write failing Deno tests first against a local stack (`supabase start`,
   `supabase functions serve`): happy path, unauthenticated, each error code, and for `deck` the privacy
   response scan (no coordinate-shaped fields or values).
4. Implement:
   - Verify the caller's JWT unless the contract says public. Public webhooks verify the vendor signature.
   - Read secrets with `Deno.env.get()`. Never log a secret, a request body with personal data, or a
     coordinate.
   - Vendor calls only through the vendor's module (`verification`, `push`).
   - Return `{ "error": { "code", "message" } }` with the right status on failure.
5. Run the tests until green. Run `security-reviewer`. Deploying is CI's job on merge; never run
   `supabase functions deploy` yourself.
