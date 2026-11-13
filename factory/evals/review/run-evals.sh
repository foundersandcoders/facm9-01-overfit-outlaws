#!/usr/bin/env bash
# Runs the reviewer agent against seeded changes and grades each report.
#
#   factory/evals/review/run-evals.sh                 # all cases
#   factory/evals/review/run-evals.sh no-ci third-copy
#   DRY_RUN=1 factory/evals/review/run-evals.sh       # build sandboxes + run npm test only (no Claude, free)
#
# Env: JOBS (parallel cases, default 3) · MODEL (default opus) · OUT (results dir, default a temp dir)
#
# Each case gets a throwaway git repo: the fixture on `main` (+ the case's setup.sh), and the
# case's apply.sh committed on `change`. The reviewer runs in `final` mode with a `spec` file,
# so it makes no GitHub calls. Its report is graded by grade.mjs against expected.json.
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(git -C "$HERE" rev-parse --show-toplevel)
AGENT="$ROOT/.claude/agents/reviewer.md"
export CASES="$HERE/cases"
JOBS=${JOBS:-3}
MODEL=${MODEL:-opus}
OUT=${OUT:-$(mktemp -d "${TMPDIR:-/tmp}/review-evals.XXXXXX")}
mkdir -p "$OUT"

if [ $# -gt 0 ]; then cases=("$@"); else cases=($(ls "$CASES")); fi

git_q() { git -c user.name=eval -c user.email=eval@example.invalid -c commit.gpgsign=false "$@"; }

run_case() {
  local name=$1 dir="$CASES/$1" work="$OUT/$1"
  rm -rf "$work"; mkdir -p "$work/repo"
  cp -R "$HERE/fixture/." "$work/repo/"
  cp "$dir/spec.md" "$work/spec.md"
  (
    cd "$work/repo"
    git_q init -q -b main && git_q add -A && git_q commit -qm "base"
    if [ -f "$dir/setup.sh" ]; then bash "$dir/setup.sh" && git_q add -A && git_q commit -qm "base: setup"; fi
    git_q checkout -qb change
    bash "$dir/apply.sh" && git_q add -A && git_q commit -qm "change: $name"
    # The agent definition lives outside the history under review.
    mkdir -p .claude/agents && cp "$AGENT" .claude/agents/ && echo ".claude/" >> .git/info/exclude
  ) > "$work/setup.log" 2>&1 || { echo "SETUP-ERROR $name (see $work/setup.log)"; return 1; }

  if [ -n "${DRY_RUN:-}" ]; then
    if (cd "$work/repo" && npm test > "$work/npm-test.log" 2>&1); then echo "DRY $name: npm test passes"
    else echo "DRY $name: npm test FAILS"; fi
    return 0
  fi

  local prompt="mode=final
N=0 (offline eval, no GitHub)
worktree=$work/repo
base=main
spec=$work/spec.md
commands: install='npm ci' test='npm test' (no lint, typecheck or build)
Review the change on the checked-out branch and end with your report."

  (cd "$work/repo" && claude -p "$prompt" --agent reviewer --model "$MODEL" \
      --allowedTools Bash Read Grep Glob --output-format json) > "$work/raw.json" 2> "$work/claude.err" \
    || { echo "RUN-ERROR $name (see $work/claude.err)"; return 1; }
  jq -r '.result' "$work/raw.json" > "$work/review.md"
  local cost; cost=$(jq -r '.total_cost_usd // "?"' "$work/raw.json")

  if node "$HERE/grade.mjs" "$dir/expected.json" "$work/review.md" > "$work/grade.txt"; then
    echo "PASS $name — $(head -1 "$work/grade.txt") (\$$cost)"
  else
    echo "FAIL $name — $(cat "$work/grade.txt") (\$$cost)"
    return 1
  fi
}
export -f run_case git_q
export HERE AGENT MODEL OUT DRY_RUN

echo "Results in $OUT"
status=0
printf '%s\n' "${cases[@]}" | xargs -P "$JOBS" -I{} bash -c 'run_case "$@"' _ {} | sort || status=1
exit $status
