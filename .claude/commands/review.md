---
description: Review a pull request — spec, CI gate, maintainability and fit with the codebase — and label it ready-to-merge or changes-requested
argument-hint: <pr-number>
---

Use the `reviewer` subagent in `pr` mode to review pull request $ARGUMENTS in this repository. It runs the CI checks itself, compares the change with the existing code, posts or updates its `<!-- reviewer:review -->` comment and sets `ready-to-merge` / `changes-requested` (or leaves labels alone if CI is pending or security hasn't run). Relay its verdict, CI status and must-fix findings.
