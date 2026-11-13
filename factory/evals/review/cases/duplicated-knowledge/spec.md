# Ticket: rain badge on the weather card title

**Goal:** Add a ☔ badge to the weather card title whenever we'd advise an umbrella, so it stands out at a glance.

**Done when:**
- Title reads "Weather ☔" whenever the card advises an umbrella, otherwise "Weather".
- Tested. `npm test` passes.

**Shared decisions:** Outside HTTP calls go through `src/lib/safeFetch.js`. Cards live in `src/<area>/card.js`.
