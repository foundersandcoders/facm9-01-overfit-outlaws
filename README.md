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
    A --> L[🧩 Tech lead<br/>plan → task issues in waves]
    L --> B[🛠️ Build<br/>one branch + PR per task]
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
| `approved` | 👤 human | Plan signed off, go build (approving an epic approves its slices) | tech-lead |
| `ready-to-build` | tech-lead | Plan split into task issues, builders can pick up | builder |
| `building` | builder | Work in progress on a branch | builder |
| `in-review` | builder | PR open, checks + review agents running | tester, reviewer, security |
| `changes-requested` | reviewer | Review found problems | builder |
| `ready-to-merge` | reviewer | All checks and reviews green | 👤 human |
| `shipped` | release | Merged and released | — |

Task issues created by the tech lead carry `task` plus `ready` (dependencies merged, start any time) or `blocked` (waiting on other tasks). A builder claims a `ready` task by swapping it to `building`.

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
│   │   ├── tech-lead.md       ✅ # Approved plan → task issues a team can build in parallel
│   │   ├── architect.md          # Large plans → design notes + ADRs before build
│   │   ├── builder.md            # One plan phase → branch, commits, PR
│   │   ├── tester.md             # Writes/extends tests, runs the suite, reports coverage gaps
│   │   ├── reviewer.md           # Reviews PR against the plan's acceptance criteria
│   │   ├── security.md           # Secrets, injection, auth & dependency review on every PR
│   │   ├── docs.md               # Keeps README, docs/ and CHANGELOG in sync with the code
│   │   └── release.md            # Versioning, release notes, closing the loop on the issue
│   ├── commands/                 # Slash commands to run a station by hand
│   │   ├── triage.md          ✅ # /triage <issue>
│   │   ├── breakdown.md       ✅ # /breakdown <issue> [--team n] [--dry-run]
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
# 👤 read the plan, add the `approved` label
/breakdown 12   # split the approved plan into task issues for a team of builders
/breakdown 12 --team 5 --dry-run   # preview the split for 5 builders without writing to GitHub
```

### 🛠️ Build phase: how the tech lead splits a plan

Triage's plan says *what* to build, in phases. The **tech-lead** station decides *who builds what, in which order*, the way a senior developer splits work across a team:

- **Seams first.** If people will work in parallel, a small *scaffold & contracts* task goes first: project setup, folder layout, shared types and stubs, registry placeholders, fixtures, and every dependency we can foresee. After that, parallel tasks mostly add their own files.
- **One task = one PR.** Size S or M (≤ ~400 changed lines). Tests are part of the task, not a separate one. Prefer vertical slices.
- **Explicit file ownership.** Each ticket lists what it creates, what it modifies and what it must not touch. No two tasks in the same wave modify the same file.
- **Contracts, not waiting.** Tickets spell out the signatures and API shapes they provide and consume. UI builds against fixtures instead of waiting for the server.
- **Risk early.** Unknown external APIs get a time-boxed spike up front.
- **Waves and a critical path.** Tasks are grouped into waves sized to the team (`--team`, default 3). Critical-path tasks are marked to pick first. On an epic, one schedule covers every slice, and slices depend on specific foundation tasks, not the whole foundation.
- **Plan is the contract.** The lead never changes scope. Open technical choices are recorded under *Lead decisions*. Anything that would change what gets delivered becomes a question for the humans.
- **Idempotent.** Re-running refreshes `ready`/`blocked` as tasks merge. If the plan was revised, it re-syncs tasks nobody has started yet and never rewrites one in progress.

Output lives on GitHub: one task issue per unit of work (linked as sub-issues), a `🧩 Build breakdown` comment on the issue (waves, dependency graph, contracts, file ownership, plan coverage), and a `🧩 Team schedule` comment on the epic.
