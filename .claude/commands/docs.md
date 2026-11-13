---
description: Write the change record for an approved ready-to-merge PR into its app's docs folder
argument-hint: <pr-number>
---

Use the `docs` subagent to document pull request $ARGUMENTS in this repository. It writes or updates the change record in `apps/<app-name>/docs/`, covering the original issue, the approved plan, what was implemented, and the risks, responsibilities and impacts. Relay its final report.
