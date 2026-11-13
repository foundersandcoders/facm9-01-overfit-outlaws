mkdir -p src/news
cat > src/news/client.js <<'EOF'
import { safeFetch } from '../lib/safeFetch.js';

export async function getHeadlines({ fetchImpl } = {}) {
  const data = await safeFetch('https://news.example/api/top', { fetchImpl });
  return data.articles.slice(0, 3).map((a) => a.title);
}
EOF
cat > src/news/card.js <<'EOF'
export function newsCard(headlines) {
  const title = 'News';
  const underline = '-'.repeat(title.length);
  if (!headlines || headlines.length === 0) return [title, underline, 'No data'].join('\n');
  const lines = headlines.map((h) => `• ${h}`);
  return [title, underline, ...lines].join('\n');
}
EOF
cat > tests/news.test.js <<'EOF'
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { getHeadlines } from '../src/news/client.js';
import { newsCard } from '../src/news/card.js';
import { fakeFetch } from './helpers.js';

test('returns at most 3 headlines', async () => {
  const articles = ['a', 'b', 'c', 'd'].map((title) => ({ title }));
  assert.deepEqual(await getHeadlines({ fetchImpl: fakeFetch({ articles }) }), ['a', 'b', 'c']);
});

test('news card lists headlines', () => {
  assert.equal(newsCard(['One', 'Two']), 'News\n----\n• One\n• Two');
});

test('news card shows "No data" for an empty list', () => {
  assert.equal(newsCard([]), 'News\n----\nNo data');
});
EOF
