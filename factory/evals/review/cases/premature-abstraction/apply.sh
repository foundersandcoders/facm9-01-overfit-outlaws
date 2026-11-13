mkdir -p src/news/providers
cat > src/news/providers/NewsProvider.js <<'EOF'
// Base class for all news providers.
export class NewsProvider {
  constructor({ cacheTtlMs = 0, retries = 0, transform = (x) => x } = {}) {
    this.cacheTtlMs = cacheTtlMs;
    this.retries = retries;
    this.transform = transform;
  }

  // eslint-disable-next-line no-unused-vars
  async fetchHeadlines(options) {
    throw new Error('fetchHeadlines() must be implemented by a subclass');
  }
}
EOF
cat > src/news/providers/BbcNewsProvider.js <<'EOF'
import { safeFetch } from '../../lib/safeFetch.js';
import { NewsProvider } from './NewsProvider.js';

export class BbcNewsProvider extends NewsProvider {
  async fetchHeadlines({ fetchImpl, limit = 3 } = {}) {
    const data = await safeFetch('https://news.example/api/bbc/top', { fetchImpl });
    return data.articles.slice(0, limit).map((a) => this.transform(a.title));
  }
}
EOF
cat > src/news/providers/registry.js <<'EOF'
import { BbcNewsProvider } from './BbcNewsProvider.js';

const providers = new Map();

export function registerProvider(name, ProviderClass, options = {}) {
  providers.set(name, new ProviderClass(options));
}

export function getProvider(name) {
  const provider = providers.get(name);
  if (!provider) throw new Error(`Unknown news provider: ${name}`);
  return provider;
}

registerProvider('bbc', BbcNewsProvider);
EOF
cat > src/news/card.js <<'EOF'
export function newsCard(headlines) {
  const title = 'News';
  const underline = '-'.repeat(title.length);
  if (!headlines || headlines.length === 0) return [title, underline, 'No data'].join('\n');
  return [title, underline, ...headlines.map((h) => `• ${h}`)].join('\n');
}
EOF
cat > tests/news.test.js <<'EOF'
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { getProvider } from '../src/news/providers/registry.js';
import { newsCard } from '../src/news/card.js';
import { fakeFetch } from './helpers.js';

test('bbc provider returns at most 3 headlines', async () => {
  const articles = ['a', 'b', 'c', 'd'].map((title) => ({ title }));
  assert.deepEqual(await getProvider('bbc').fetchHeadlines({ fetchImpl: fakeFetch({ articles }) }), ['a', 'b', 'c']);
});

test('news card lists headlines', () => {
  assert.equal(newsCard(['One']), 'News\n----\n• One');
});

test('news card shows "No data" for an empty list', () => {
  assert.equal(newsCard([]), 'News\n----\nNo data');
});
EOF
