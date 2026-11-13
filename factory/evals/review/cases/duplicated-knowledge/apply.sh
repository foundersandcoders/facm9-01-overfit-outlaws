cat > src/weather/card.js <<'EOF'
import { formatTemp } from '../lib/format.js';
import { umbrellaAdvice } from './advice.js';

export function weatherCard(forecast) {
  const title = forecast && forecast.rainChance >= 40 ? 'Weather ☔' : 'Weather';
  const underline = '-'.repeat(title.length);
  if (!forecast) return [title, underline, 'No data'].join('\n');
  const lines = [`Now: ${formatTemp(forecast.tempC)}`, umbrellaAdvice(forecast.rainChance)];
  return [title, underline, ...lines].join('\n');
}
EOF
# The existing card test uses 55% rain, so its title now carries the badge.
sed -i 's|/^Weather\\n-------\\n/|/^Weather ☔\\n/|' tests/weather.test.js
cat >> tests/weather.test.js <<'EOF'

test('title gets a rain badge when an umbrella is advised', () => {
  assert.match(weatherCard({ tempC: 10, rainChance: 40 }), /^Weather ☔\n/);
  assert.match(weatherCard({ tempC: 10, rainChance: 39 }), /^Weather\n/);
});
EOF
