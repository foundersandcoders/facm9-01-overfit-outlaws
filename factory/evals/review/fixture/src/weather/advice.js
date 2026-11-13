// Percent chance of rain at or above which we suggest an umbrella.
export const UMBRELLA_RAIN_CHANCE = 40;

export function umbrellaAdvice(rainChance) {
  return rainChance >= UMBRELLA_RAIN_CHANCE ? 'Take an umbrella' : 'No umbrella needed';
}
