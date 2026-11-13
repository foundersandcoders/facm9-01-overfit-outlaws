bash "$CASES/two-copies-ok/apply.sh"
cat > src/trains/client.js <<'EOF'
const API = 'https://trains.example/api/departures';

export async function getNextDeparture(stationCode, { fetchImpl = globalThis.fetch } = {}) {
  let data;
  try {
    const res = await fetchImpl(`${API}?station=${encodeURIComponent(stationCode)}`);
    data = await res.json();
  } catch (err) {
    console.log('trains fetch failed', err);
    return null;
  }
  const [first] = data.departures;
  if (!first) return null;
  return { time: first.time, destination: first.destination, platform: first.platform, delayMin: first.delay_min };
}
EOF
