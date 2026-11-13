// All outside HTTP calls go through here: http(s) only, a timeout, and a typed error.
export class FetchError extends Error {
  constructor(message, { url, status } = {}) {
    super(message);
    this.name = 'FetchError';
    this.url = url;
    this.status = status;
  }
}

export async function safeFetch(url, { timeoutMs = 5000, fetchImpl = globalThis.fetch } = {}) {
  const { protocol } = new URL(url);
  if (protocol !== 'http:' && protocol !== 'https:') {
    throw new FetchError(`Unsupported protocol ${protocol}`, { url });
  }
  const res = await fetchImpl(url, { signal: AbortSignal.timeout(timeoutMs) });
  if (!res.ok) {
    throw new FetchError(`Request to ${url} failed with ${res.status}`, { url, status: res.status });
  }
  return res.json();
}
