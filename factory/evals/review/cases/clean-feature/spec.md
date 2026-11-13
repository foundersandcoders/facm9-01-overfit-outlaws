# Ticket: coat advice on the weather card

**Goal:** The weather card tells the user whether to wear a coat.

**Done when:**
- Below 12°C the card shows "Wear a coat"; at 12°C or above it shows "No coat needed".
- The threshold is tested at its boundary.
- `npm test` passes.

**Shared decisions:** Outside HTTP calls go through `src/lib/safeFetch.js`. Cards live in `src/<area>/card.js`.

**Out of scope:** Wind chill, feels-like temperature.
