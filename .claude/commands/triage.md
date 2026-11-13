---
description: Triage a GitHub issue — ask for context, post a plan, or split into planned sub-issues
argument-hint: <issue-number> [--split | --no-split]
---

Use the `triage` subagent to triage GitHub issue $ARGUMENTS in this repository. Pass any `--split` / `--no-split` flag through to it unchanged (no flag means the agent decides whether the issue is large enough to split). Relay its final report.
