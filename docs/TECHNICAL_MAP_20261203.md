# Technical Map

This map describes the public reference implementation and separates tested behavior from design intent. Every major claim links to a source file or an evidence record.

## Runtime collaboration flow

```text
human scope + acceptance criteria
          |
          v
Task schema --> selected runtime --> bounded worktree/branch
          |                              |
          v                              v
Result schema <---- tests and evidence <---- local bridge / GitHub handoff
          |
          v
human review before high-impact write
```

The design uses native capabilities in each runtime. The repository coordinates task and result contracts, branch/worktree boundaries, and a local JSONL mailbox. It does not claim operating-system-level isolation for unattended cross-project writes.

## Technology and tool map

| Layer | Technology or tool | Evidence | Responsibility |
| --- | --- | --- | --- |
| Contracts | JSON Schema | `github_handoff/task.schema.json`, `github_handoff/result.schema.json` | Validate task inputs and result envelopes |
| Handoff CLI | Python 3.11+ | `github_handoff/`, `pyproject.toml` | Read an approved GitHub task and emit a bounded result |
| Local bridge | Python, JSONL mailbox, file locks | `local_bridge/bridge_server.py` | Exchange messages between local runtimes with a shared mailbox boundary |
| Runtime policy | Markdown protocol and runbooks | `shared/rules/`, `docs/`, `RUNBOOK_GITHUB_HANDOFF_20260929.md` | Define role separation, one-hop delegation and human approval points |
| Integration surface | GitHub Issues and Git branches | `.github/ISSUE_TEMPLATE/`, `github_handoff/` | Represent work intake and isolate changes for review |
| Validation | pytest | `tests/`, `local_bridge/test_bridge_server.py` | Test parsing, CLI behavior, bridge behavior and failure paths |
| Documentation site | Jekyll-compatible Markdown/HTML | `docs/_config.yml`, `docs/*.html` | Publish architecture, privacy and status material |

## Planning and delivery model

1. Define the task, write scope, acceptance checks, and approval boundary.
2. Select the runtime that already has the required capability.
3. Execute in an isolated branch or worktree and keep the task/result envelope traceable.
4. Validate schema, bridge, CLI, and changed behavior locally.
5. Return a result with changed files, tests, risks, and handoff details.
6. Require human review before high-impact external writes.

## Red-team reading notes

- A recorded cross-runtime read-only handoff on 2026-10-20 is evidence for that scenario only.
- The README records a 2026-10-22 retest timeout, so live two-way desktop handoff remains an open limitation.
- The public source contains configuration examples and synthetic evidence. It must not be used as proof of enterprise identity, authorization, or unattended write isolation.

## Portfolio reading order

Read [ARCHITECTURE.md](ARCHITECTURE.md), then [PRIVACY_AND_TRUST.md](PRIVACY_AND_TRUST.md), and inspect the schemas and tests. Use [STATUS_AND_ROADMAP.md](STATUS_AND_ROADMAP.md) to distinguish implemented behavior from planned work.
