---
description: Build phase — split an approved plan into team-sized task issues (waves, contracts, file ownership)
argument-hint: <issue-number> [--team <n>] [--dry-run]
---

Use the `tech-lead` subagent to break down GitHub issue $ARGUMENTS in this repository. Pass any `--team <n>` / `--dry-run` flags through to it unchanged (defaults: a team of 3 builders, publish to GitHub). Relay its final report, including the tasks the team should start first.
