// A fake fetch that returns `body` as JSON with the given status.
export function fakeFetch(body, { status = 200 } = {}) {
  return async () => ({ ok: status >= 200 && status < 300, status, json: async () => body });
}
