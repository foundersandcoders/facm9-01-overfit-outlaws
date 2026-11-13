import { formatTemp } from '../lib/format.js';
import { umbrellaAdvice } from './advice.js';

export function weatherCard(forecast) {
  const title = 'Weather';
  const underline = '-'.repeat(title.length);
  if (!forecast) return [title, underline, 'No data'].join('\n');
  const lines = [`Now: ${formatTemp(forecast.tempC)}`, umbrellaAdvice(forecast.rainChance)];
  return [title, underline, ...lines].join('\n');
}
