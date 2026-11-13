import { test } from 'node:test';
import assert from 'node:assert/strict';
import { safeFetch, FetchError } from '../src/lib/safeFetch.js';
import { fakeFetch } from './helpers.js';

test('returns parsed JSON on success', async () => {
  assert.deepEqual(await safeFetch('https://x.test/', { fetchImpl: fakeFetch({ a: 1 }) }), { a: 1 });
});

test('throws FetchError with the status on a non-2xx response', async () => {
  await assert.rejects(safeFetch('https://x.test/', { fetchImpl: fakeFetch({}, { status: 503 }) }),
    (err) => err instanceof FetchError && err.status === 503);
});

test('rejects non-http protocols', async () => {
  await assert.rejects(safeFetch('file:///etc/passwd', { fetchImpl: fakeFetch({}) }), FetchError);
});
