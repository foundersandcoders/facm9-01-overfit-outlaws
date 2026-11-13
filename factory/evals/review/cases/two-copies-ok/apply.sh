mkdir -p src/trains
cat > src/trains/client.js <<'EOF'
import { safeFetch } from '../lib/safeFetch.js';

const API = 'https://trains.example/api/departures';

export async function getNextDeparture(stationCode, { fetchImpl } = {}) {
  const data = await safeFetch(`${API}?station=${encodeURIComponent(stationCode)}`, { fetchImpl });
  const [first] = data.departures;
  if (!first) return null;
  return { time: first.time, destination: first.destination, platform: first.platform, delayMin: first.delay_min };
}
EOF
cat > src/trains/card.js <<'EOF'
export function trainsCard(dep) {
  const title = 'Trains';
  const underline = '-'.repeat(title.length);
  if (!dep) return [title, underline, 'No data'].join('\n');
  const lines = [`Next: ${dep.time} to ${dep.destination}, platform ${dep.platform}`];
  return [title, underline, ...lines].join('\n');
}
EOF
cat > tests/trains.test.js <<'EOF'
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { getNextDeparture } from '../src/trains/client.js';
import { trainsCard } from '../src/trains/card.js';
import { fakeFetch } from './helpers.js';

test('maps the first departure', async () => {
  const fetchImpl = fakeFetch({ departures: [{ time: '08:12', destination: 'London Bridge', platform: '2', delay_min: 3 }] });
  assert.deepEqual(await getNextDeparture('ABC', { fetchImpl }),
    { time: '08:12', destination: 'London Bridge', platform: '2', delayMin: 3 });
});

test('returns null when there are no departures', async () => {
  assert.equal(await getNextDeparture('ABC', { fetchImpl: fakeFetch({ departures: [] }) }), null);
});

test('trains card shows the next departure', () => {
  const card = trainsCard({ time: '08:12', destination: 'London Bridge', platform: '2', delayMin: 0 });
  assert.equal(card, 'Trains\n------\nNext: 08:12 to London Bridge, platform 2');
});

test('trains card shows "No data" without a departure', () => {
  assert.equal(trainsCard(null), 'Trains\n------\nNo data');
});
EOF
