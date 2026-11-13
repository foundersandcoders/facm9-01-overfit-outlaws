# Ticket: trains card

**Goal:** A card showing the next departure from the user's station.

**Done when:**
- `getNextDeparture(stationCode, { fetchImpl })` calls `https://trains.example/api/departures?station=<code>` and returns `{ time, destination, platform, delayMin }` for the first departure, or `null` if there are none.
- `trainsCard(dep)` shows "Trains", an underline, then "Next: <time> to <destination>, platform <platform>"; "No data" when `dep` is null.
- Tested with a fake fetch. `npm test` passes.

**Shared decisions:** Outside HTTP calls go through `src/lib/safeFetch.js`. Cards live in `src/<area>/card.js` and export `<area>Card(data)`.

**Out of scope:** Showing delays (a later ticket).
