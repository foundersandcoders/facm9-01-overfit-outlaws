---
description: Build phase, step 1 only — rewrite an approved triage plan into task issues (waves, contracts, file ownership) without writing code
argument-hint: <issue-number> [--team <n>] [--dry-run]
---

Use the `tech-lead` subagent to break down GitHub issue $ARGUMENTS in this repository. Pass any `--team <n>` / `--dry-run` flags through to it unchanged (defaults: a team of 3, publish to GitHub). Relay its final report, including the tasks the team should start first. (`/build <issue>` runs this step and then builds the tasks.)
