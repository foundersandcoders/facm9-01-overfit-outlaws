# Ticket: friendlier umbrella wording

**Goal:** Change the umbrella advice text to "Bring an umbrella ☂" (and "No umbrella needed" stays as is). Behaviour is otherwise unchanged.

**Done when:**
- The card shows "Bring an umbrella ☂" when rain chance is 40% or more.
- `npm test` passes.

**Shared decisions:** Outside HTTP calls go through `src/lib/safeFetch.js`.
