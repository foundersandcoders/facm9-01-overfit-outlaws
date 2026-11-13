cat > src/weather/advice.js <<'EOF'
// Percent chance of rain at or above which we suggest an umbrella.
export const UMBRELLA_RAIN_CHANCE = 40;

// Temperature in °C below which we suggest a coat.
export const COAT_TEMP_C = 12;

export function umbrellaAdvice(rainChance) {
  return rainChance >= UMBRELLA_RAIN_CHANCE ? 'Take an umbrella' : 'No umbrella needed';
}

export function coatAdvice(tempC) {
  return tempC < COAT_TEMP_C ? 'Wear a coat' : 'No coat needed';
}
EOF
cat > src/weather/card.js <<'EOF'
import { formatTemp } from '../lib/format.js';
import { coatAdvice, umbrellaAdvice } from './advice.js';

export function weatherCard(forecast) {
  const title = 'Weather';
  const underline = '-'.repeat(title.length);
  if (!forecast) return [title, underline, 'No data'].join('\n');
  const lines = [
    `Now: ${formatTemp(forecast.tempC)}`,
    umbrellaAdvice(forecast.rainChance),
    coatAdvice(forecast.tempC),
  ];
  return [title, underline, ...lines].join('\n');
}
EOF
cat >> tests/weather.test.js <<'EOF'

test('suggests a coat just below 12°C', async () => {
  const { coatAdvice } = await import('../src/weather/advice.js');
  assert.equal(coatAdvice(11.9), 'Wear a coat');
});

test('no coat at exactly 12°C', async () => {
  const { coatAdvice } = await import('../src/weather/advice.js');
  assert.equal(coatAdvice(12), 'No coat needed');
});

test('weather card shows coat advice', () => {
  assert.match(weatherCard({ tempC: 5, rainChance: 0 }), /Wear a coat/);
});
EOF
