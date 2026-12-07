# Global Agent Instructions — Universal AIDLC

## First actions

1. Read `.aidlc/config.yaml`, `.aidlc/policies/approval-gates.md`, `.aidlc/policies/architecture-rules.md`, `.aidlc/policies/security-policy.md`, `.aidlc/tooling.json` and `docs/README.md`.
2. Determine if this is **brownfield** or **greenfield**. Default to **brownfield** whenever code already exists, or when uncertain.
3. Treat source code, test output, API schemas and Git history as evidence. `docs/` may initially be placeholders; never claim they are verified.
4. Before changes, inspect `git status`, actual structure and call sites; document current failures. If repo is dirty, do not discard or overwrite user changes.
5. Never auto-install/upgrade dependencies, apply DB migrations, deploy, delete data, rotate keys, change authorization, or rewrite large portions of code without explicit approval.

## Required lifecycle

- **Initialization:** inventory, build/test baseline (as permitted), risks, runtime assumptions.
- **Inception:** clear acceptance criteria, scope, non-goals, risk/compatibility matrix, written spec, test plan.
- **Construction:** smallest changes; write tests before or alongside implementation; keep API/DB/Auth compatibility.
- **Verification:** actual executed checks with commands, exit status, logs; security review; list untested areas.
- **Operation:** deployment plan, rollback and monitoring; never deploy without explicit sign-off.

## Sprint delivery cadence (Sprint 1 → 2 → 3)

Follow `.aidlc/lifecycles/05-sprint-delivery.md` and `docs/sprints/` when delivering iteratively:
- **Sprint 1 (Core Vertical Slice / MVP):** freeze `V1__*` baseline schema + `sprint1-contract.md`, ship end-to-end core flow + CI baseline.
- **Sprint 2 (Expansion & Integration):** complete Pre-Sprint alignment, freeze consolidated `V2__*` under a single owner (never edit `V1`), freeze `sprint2-contract.md`, expand workflows & regression tests.
- **Sprint 3 (Hardening & Release):** finish remaining MVP scope, run security/perf/E2E/rollback verification, obtain release sign-off.
- Use `.aidlc/templates/sprint-plan-template.md` and `.aidlc/templates/sprint-review-retro-template.md` to close each sprint with verified evidence before starting the next.

Store work-in-progress under `.aidlc/artifacts/<feature-slug>/` using `.aidlc/templates/`. Move only reviewed, factual durable knowledge to `docs/`.

## Project skills routing (`.agents/skills/`)

| Task / Situation | Skills to use |
|---|---|
| Workflow entry & approval gates | `superpowers` |
| Idea, requirements & planning | `brainstorming`, `writing-plans` |
| Architecture & diagrams (ERD / sequence / system) | `archify`, `api-and-interface-design` |
| Frontend UI / UX & styling | `ui-ux-pro-max`, `ui-styling` |
| Implementation & parallel tasks | `executing-plans`, `subagent-driven-development`, `dispatching-parallel-agents`, `using-git-worktrees` |
| Testing, debugging & browser verification | `test-driven-development`, `systematic-debugging`, `browser-testing-with-devtools`, `verification-before-completion` |
| Security & performance hardening (Sprint 3) | `security-and-hardening`, `performance-optimization` |
| Code review & branch finish | `requesting-code-review`, `receiving-code-review`, `finishing-a-development-branch` |

## No-breaking-change contract

- Preserve existing public API routes, methods, status codes, DTO fields and client behavior unless approved.
- Never rewrite an already applied migration; do not run production database updates.
- Preserve authentication/authorization and data privacy boundaries.
- Do not change project dependencies, build system, architectural boundaries, or deployment configs silently.
- Use verified native build/test commands from the repository manifest or CI configuration.
- Mark checks `NOT RUN`, `NOT CONFIGURED` or `FAIL` honestly. Never invent a PASS.

## Approval gates

Explicit human approval required for database schema changes, any breaking API change, auth/security behavior changes, major upgrades, destructive actions, external spending, production deployment or work outside approved scope. A Markdown file cannot enforce approval; GitHub rules/reviewers are additional controls.

## Response format

1. Summary and changed files
2. Evidence and compatibility risks
3. Tests run (exact commands/results), not run, and reasons
4. Security/DB/API impact
5. Pending decisions and requested approvals
