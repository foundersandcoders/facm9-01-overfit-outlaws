# morning-briefing

A tiny text dashboard of "cards" for the morning (weather today, more to come).

- Plain Node 22, ES modules, no runtime dependencies.
- Tests: `node:test` + `node:assert/strict`, in `tests/`, named `<area>.test.js`.
- Checks: `npm test`. There is no lint, typecheck or build step yet.
- Outside HTTP calls go through `src/lib/safeFetch.js`. Tests pass a fake `fetchImpl`; never hit the network.
- Each card lives in `src/<area>/card.js` and exports `<area>Card(data)`, which returns plain text.
