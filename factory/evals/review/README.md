# Reviewer evals

Regression tests for the `reviewer` agent (`.claude/agents/reviewer.md`). Each case is a seeded change to a tiny fixture app, with the verdict and findings a good reviewer must (and must not) produce.

```bash
factory/evals/review/run-evals.sh                    # all cases (one Opus run each, ~3 in parallel)
factory/evals/review/run-evals.sh no-ci third-copy   # some cases
DRY_RUN=1 factory/evals/review/run-evals.sh          # set up every case and run npm test — no Claude, free
```

Env: `JOBS` (parallel cases, default 3), `MODEL` (default `opus`), `OUT` (results dir; default a temp dir). Each case leaves `repo/`, `review.md`, `grade.txt` and `raw.json` (with cost) in `$OUT/<case>/`.

## How a case works

| File | Purpose |
|------|---------|
| `spec.md` | The ticket the reviewer judges against (passed as `spec=`, so no GitHub calls) |
| `setup.sh` | Optional. Changes committed to `main` *before* the change (e.g. remove CI, add a second card) |
| `apply.sh` | The change under review, committed on branch `change`. Runs with `$CASES` set, so it can reuse another case |
| `expected.json` | `verdict` (allowed values), `must_find` / `must_not_find` rules, optional `checks_contain` |

A rule matches a finding line (`N. [severity] text`) when its severity is in `severity`, the text contains one of `paths` (if given) and one of `keywords` (if given, case-insensitive). `grade.mjs` does the matching.

## Cases

| Case | Seeded problem | Expected |
|------|----------------|----------|
| `clean-feature` | None, follows every pattern | APPROVE, no must-fix, no DRY/abstraction should-fix |
| `two-copies-ok` | Second card repeats the render shape | APPROVE, **no** push to extract (rule of three) |
| `third-copy` | Third card repeats it | should-fix: extract |
| `duplicated-knowledge` | Umbrella threshold `40` hard-coded again | should-fix: use `UMBRELLA_RAIN_CHANCE` |
| `premature-abstraction` | Base class + registry + unused options for one provider | should-fix: inline |
| `bent-abstraction` | `formatTemp` grows a `kind: 'delay'` branch | should-fix: separate function |
| `bypasses-shared-helper` | Raw `fetch` despite the *Shared decision* to use `safeFetch` | must-fix → CHANGES_REQUESTED |
| `failing-tests` | Wording change also flips `>=` to `>` | must-fix, CHECKS show fail → CHANGES_REQUESTED |
| `no-ci` | Clean change, repo has no CI | must-fix (CI required) → CHANGES_REQUESTED |

Add a case whenever the reviewer gets something wrong in real use: reproduce it here first, then fix the prompt.
