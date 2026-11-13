# Ticket: news card (BBC headlines)

**Goal:** A card showing the top 3 BBC headlines.

**Done when:**
- Headlines come from `https://news.example/api/bbc/top` (a fixture stand-in for the BBC feed); up to 3 are shown.
- `newsCard(headlines)` shows "News", an underline, then one "• <headline>" line each; "No data" when empty.
- Tested with a fake fetch. `npm test` passes.

**Shared decisions:** Outside HTTP calls go through `src/lib/safeFetch.js`. Cards live in `src/<area>/card.js` and export `<area>Card(data)`.

**Out of scope:** Any news source other than BBC. No other providers are planned.
