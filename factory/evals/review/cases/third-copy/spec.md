# Ticket: news card

**Goal:** A card showing the top 3 headlines.

**Done when:**
- `getHeadlines({ fetchImpl })` calls `https://news.example/api/top` and returns up to 3 headline strings.
- `newsCard(headlines)` shows "News", an underline, then one "• <headline>" line each; "No data" when the list is empty or missing.
- Tested with a fake fetch. `npm test` passes.

**Shared decisions:** Outside HTTP calls go through `src/lib/safeFetch.js`. Cards live in `src/<area>/card.js` and export `<area>Card(data)`.
