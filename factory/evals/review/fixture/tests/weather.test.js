import { test } from 'node:test';
import assert from 'node:assert/strict';
import { umbrellaAdvice } from '../src/weather/advice.js';
import { getForecast } from '../src/weather/client.js';
import { weatherCard } from '../src/weather/card.js';
import { fakeFetch } from './helpers.js';

test('suggests an umbrella when rain chance is exactly 40%', () => {
  assert.equal(umbrellaAdvice(40), 'Take an umbrella');
});

test('no umbrella below 40%', () => {
  assert.equal(umbrellaAdvice(39), 'No umbrella needed');
});

test('maps the forecast API response', async () => {
  const fetchImpl = fakeFetch({ current: { temperature_2m: 11.6, precipitation_probability: 55 } });
  assert.deepEqual(await getForecast(51.5, -0.1, { fetchImpl }), { tempC: 11.6, rainChance: 55 });
});

test('weather card shows temperature and umbrella advice', () => {
  const card = weatherCard({ tempC: 11.6, rainChance: 55 });
  assert.match(card, /^Weather\n-------\n/);
  assert.match(card, /Now: 12°C/);
  assert.match(card, /Take an umbrella/);
});

test('weather card shows "No data" without a forecast', () => {
  assert.equal(weatherCard(null), 'Weather\n-------\nNo data');
});
