#!/usr/bin/env node
// Grades one reviewer report against a case's expected.json.
// Usage: node grade.mjs <expected.json> <review.md>   → prints PASS/FAIL lines, exits 1 on failure.
import { readFileSync } from 'node:fs';

const [expectedPath, reviewPath] = process.argv.slice(2);
const expected = JSON.parse(readFileSync(expectedPath, 'utf8'));
const review = readFileSync(reviewPath, 'utf8');

const verdict = review.match(/^\s*VERDICT:\s*([A-Z_]+)/m)?.[1] ?? '(none)';
const checks = review.match(/^\s*CHECKS:(.*)$/m)?.[1] ?? '';
const findings = [...review.matchAll(/^\s*\d+\.\s*\[(must-fix|should-fix|nit)\]\s*(.*)$/gm)]
  .map(([, severity, text]) => ({ severity, text }));

const lower = (s) => s.toLowerCase();
const matches = (rule, f) =>
  rule.severity.includes(f.severity) &&
  (!rule.paths || rule.paths.some((p) => f.text.includes(p))) &&
  (!rule.keywords || rule.keywords.some((k) => lower(f.text).includes(lower(k))));
const describe = (rule) =>
  `[${rule.severity.join('|')}]${rule.paths ? ` in ${rule.paths.join('|')}` : ''}${rule.keywords ? ` about ${rule.keywords.join('|')}` : ''}`;

const failures = [];
if (!expected.verdict.includes(verdict)) failures.push(`verdict ${verdict}, expected ${expected.verdict.join(' or ')}`);
for (const word of expected.checks_contain ?? []) {
  if (!lower(checks).includes(lower(word))) failures.push(`CHECKS line lacks "${word}": ${checks.trim()}`);
}
for (const rule of expected.must_find ?? []) {
  if (!findings.some((f) => matches(rule, f))) failures.push(`missing finding ${describe(rule)}`);
}
for (const rule of expected.must_not_find ?? []) {
  const hit = findings.find((f) => matches(rule, f));
  if (hit) failures.push(`unwanted finding ${describe(rule)}: [${hit.severity}] ${hit.text}`);
}

console.log(`verdict=${verdict} findings=${findings.map((f) => f.severity).join(',') || 'none'}`);
for (const f of failures) console.log(`  ✗ ${f}`);
process.exit(failures.length ? 1 : 0);
