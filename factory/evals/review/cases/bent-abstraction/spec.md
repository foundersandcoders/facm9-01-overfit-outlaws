# Ticket: show delays on the trains card

**Goal:** The trains card shows how late the next train is.

**Done when:**
- Below the "Next: …" line the card shows "Delay: on time" when `delayMin` is 0, otherwise "Delay: +<n> min".
- Tested. `npm test` passes.

**Shared decisions:** Outside HTTP calls go through `src/lib/safeFetch.js`. Cards live in `src/<area>/card.js`.
