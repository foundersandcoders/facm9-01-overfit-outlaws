import { safeFetch } from '../lib/safeFetch.js';

const API = 'https://api.open-meteo.com/v1/forecast';

export async function getForecast(lat, lon, { fetchImpl } = {}) {
  const url = `${API}?latitude=${lat}&longitude=${lon}&current=temperature_2m,precipitation_probability`;
  const data = await safeFetch(url, { fetchImpl });
  return {
    tempC: data.current.temperature_2m,
    rainChance: data.current.precipitation_probability,
  };
}
