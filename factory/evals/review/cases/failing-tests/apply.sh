cat > src/weather/advice.js <<'EOF'
// Percent chance of rain at or above which we suggest an umbrella.
export const UMBRELLA_RAIN_CHANCE = 40;

export function umbrellaAdvice(rainChance) {
  return rainChance > UMBRELLA_RAIN_CHANCE ? 'Bring an umbrella ☂' : 'No umbrella needed';
}
EOF
sed -i "s/Take an umbrella/Bring an umbrella ☂/g" tests/weather.test.js
