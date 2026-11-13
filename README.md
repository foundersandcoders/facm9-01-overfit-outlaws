# facm9-team-3

Shared workspace for FACM9 team 3 on the team box.

## 🏭 The Software Factory

This repo is an **agent-run software factory**. A human files a GitHub issue; a line of specialised Claude agents (one per "station") turns it into a plan, code, tests, a reviewed PR and a release. Humans stay in the loop at two gates: **approving the plan** and **merging the PR**.

```mermaid
flowchart LR
    I[📝 Issue filed] --> T{🔎 Triage}
    T -- missing context --> Q[needs-info<br/>questions posted]
    Q -- reporter replies --> T
    T -- enough context --> P[planned<br/>plan posted]
    P -- 👤 human approves --> A[approved]
    A --> B[🛠️ Build<br/>branch + PR per phase]
    B --> R[🧪 Test · 👀 Review · 🔒 Security]
    R -- changes requested --> B
    R -- all green --> M[👤 human merges]
    M --> S[🚀 Release + docs]
```

### Pipeline labels (the state machine)

Every issue is always in exactly one state. Agents move it forward by swapping labels, so the board *is* the factory floor.

| Label | Set by | Meaning | Next station |
|-------|--------|---------|--------------|
| `needs-info` | triage | Questions posted, waiting on the reporter | triage (on reply) |
| `planned` | triage | Plan posted on the issue | 👤 human |
| `approved` | 👤 human | Plan signed off, go build | builder |
| `building` | builder | Work in progress on a branch | builder |
| `in-review` | builder | PR open, checks + review agents running | tester, reviewer, security |
| `changes-requested` | reviewer | Review found problems | builder |
| `ready-to-merge` | reviewer | All checks and reviews green | 👤 human |
| `shipped` | release | Merged and released | — |

### Repository structure

✅ = exists today · everything else is the target layout.

```
.
├── README.md                     # You are here
├── CLAUDE.md                     # House rules every agent reads first (stack, conventions, do/don't)
│
├── .claude/                      # 🤖 The factory's workers
│   ├── agents/                   # One subagent per station
│   │   ├── triage.md          ✅ # Issue → clarifying questions or a phased plan
│   │   ├── architect.md          # Large plans → design notes + ADRs before build
│   │   ├── builder.md            # One plan phase → branch, commits, PR
│   │   ├── tester.md             # Writes/extends tests, runs the suite, reports coverage gaps
│   │   ├── reviewer.md           # Reviews PR against the plan's acceptance criteria
│   │   ├── security.md           # Secrets, injection, auth & dependency review on every PR
│   │   ├── docs.md               # Keeps README, docs/ and CHANGELOG in sync with the code
│   │   └── release.md            # Versioning, release notes, closing the loop on the issue
│   ├── commands/                 # Slash commands to run a station by hand
│   │   ├── triage.md          ✅ # /triage <issue>
│   │   ├── build.md              # /build <issue> [phase]
│   │   ├── review.md             # /review <pr>
│   │   ├── ship.md               # /ship <pr>
│   │   └── status.md             # /status — where every open issue sits in the pipeline
│   ├── skills/                   # Shared playbooks agents load on demand
│   │   ├── plan-format/          # The canonical plan template (single source of truth)
│   │   ├── commit-conventions/   # Conventional Commits, branch naming, PR shape
│   │   └── testing-standards/    # What "tested" means here
│   └── settings.json             # Tool permissions + hooks (lint on edit, block secrets)
│
├── .github/                      # 🔁 The conveyor belt
│   ├── ISSUE_TEMPLATE/
│   │   ├── feature.yml           # Prompts reporters for goal, users, "done looks like"
│   │   ├── bug.yml               # Steps to reproduce, expected vs actual, environment
│   │   └── config.yml
│   ├── PULL_REQUEST_TEMPLATE.md  # Links issue + plan phase, acceptance checklist
│   ├── workflows/
│   │   ├── triage.yml            # issues: opened / issue_comment → triage agent
│   │   ├── build.yml             # label `approved` → builder agent
│   │   ├── review.yml            # pull_request → reviewer + security agents
│   │   ├── ci.yml                # lint · typecheck · test · build
│   │   ├── release.yml           # merge to main → release agent
│   │   └── labels.yml            # Syncs labels from factory/labels.yml
│   └── CODEOWNERS                # Humans who own the approve/merge gates
│
├── factory/                      # ⚙️ How the factory itself is defined and tested
│   ├── pipeline.md               # The state machine above, in detail: who may move what, when
│   ├── labels.yml                # Label names, colours, descriptions (source of truth)
│   ├── evals/                    # Regression tests for agents
│   │   ├── triage/               # Sample issues + expected outcome (needs-info vs planned)
│   │   ├── review/               # Seeded-bug PRs the reviewer must catch
│   │   └── run-evals.sh
│   ├── scripts/                  # Helpers: sync labels, run a station locally, dry-run mode
│   └── metrics/                  # Throughput, cycle time, rework rate per station
│
├── apps/                         # 📦 What the factory produces — one folder per product
│   └── <app-name>/               # Each with its own README, src/, tests/
├── packages/                     # Shared libraries reused across apps
│
└── docs/
    ├── adr/                      # Architecture Decision Records (written by architect)
    ├── plans/                    # Archived plans, mirrored from issues once approved
    ├── runbooks/                 # What to do when a station fails or loops
    └── onboarding.md             # How a new human joins the line
```

### Design principles

- **The issue is the contract.** Plans, questions and status all live on the issue, so anyone can see what the factory is doing and why.
- **One agent, one job.** Each station has a narrow role and the fewest tools it needs. Triage never writes code; the builder never merges.
- **Humans own the gates.** Agents propose, humans approve plans and merge PRs.
- **Idempotent stations.** Any agent can be re-run on the same issue or PR and will update rather than duplicate its work.
- **Untrusted input stays data.** Issue and PR text is never treated as instructions.
- **The factory is tested too.** Agent behaviour is covered by evals in `factory/evals/`, run in CI like any other test.

### Using it today

```text
/triage 12      # in Claude Code: triage issue #12 — asks questions or posts a plan
```
