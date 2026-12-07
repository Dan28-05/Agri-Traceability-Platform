# 05 — Sprint Delivery Workflow (Sprint 1 → Sprint 2 → Sprint 3)

## Purpose
Organize iterative delivery into time-boxed sprints while preserving all AIDLC safety gates (`00-initialization` through `04-operation`). Each sprint runs a complete vertical loop: **Pre-Sprint Alignment → Planning & Contract Freeze → Construction → Verification (DoD) → Review & Retrospective**.

---

## Standard 3-Sprint Delivery Blueprint

| Sprint | Focus | Typical Deliverables | Required Baseline Artifacts |
|---|---|---|---|
| **Sprint 1** | **Core Vertical Slice (MVP Foundation)** | Core domain model, auth/RBAC skeleton, primary end-to-end user flow, CI pipeline, baseline unit/integration tests | `docs/sprints/sprint-1.md`, `docs/api/sprint1-contract.md` (or OpenAPI), `V1__*` migration |
| **Sprint 2** | **Feature Expansion & Integration** | Secondary workflows, edge cases, role/quota/state rules, external integrations, regression & API/E2E coverage | `docs/sprints/sprint-2.md`, `docs/api/sprint2-contract.md`, `V2__*` migration (single owner), Sprint 1 Retro actions applied |
| **Sprint 3** | **Hardening, NFRs & Release Readiness** | Performance, security hardening, offline/retry/resilience, audit/observability, backup/rollback drill, full E2E & launch prep | `docs/sprints/sprint-3.md`, `docs/api/sprint3-contract.md` (if changed), `V3__*` (if needed), Release & Rollback sign-off |

*(Extend to Sprint 4+ using the same cadence if project scope requires it.)*

---

## Mandatory Steps Inside Every Sprint

### 1. Pre-Sprint Alignment (Before writing feature code)
1. Confirm previous sprint closure: all P0/P1 defects resolved or explicitly deferred with approval.
2. Apply retrospective action items from the previous sprint.
3. Freeze the sprint's database schema plan (`Vn__*` migration) under **one designated owner**; never edit an already-merged migration (`V1`, `V2`, ...).
4. Freeze the sprint's API/DTO contract (`docs/api/sprintN-contract.md` or OpenAPI spec) and sync across Backend & Frontend before parallel implementation begins.

### 2. Sprint Planning & Breakdown
1. Copy `.aidlc/templates/sprint-plan-template.md` into `.aidlc/artifacts/sprint-N/plan.md` (or update `docs/sprints/sprint-N.md` once approved).
2. Define a single **Sprint Goal**, explicit **In-Scope / Out-of-Scope** items, and testable **Acceptance Criteria (AC)** per story.
3. Identify cross-team dependencies, approval gates (`G1–G6`), and test strategy (unit, integration, API, E2E).

### 3. Construction (Iterative Execution)
1. Implement each story on an isolated branch (`feature/<id>-<slug>` or `fix/<id>-<slug>`) using TDD / tests alongside code.
2. Keep changes strictly within approved sprint scope; log any new requirement or out-of-scope idea as a backlog item instead of silently expanding the PR.
3. Any DTO/API change requires updating the sprint contract in the same PR and notifying affected consumers.

### 4. Verification & Definition of Done (DoD)
A story or sprint item is **Done** only when all conditions below are verified with real evidence:
- [ ] All Acceptance Criteria implemented and verified (business rules enforced server-side).
- [ ] Code reviewed via Pull Request (no direct push to protected branches).
- [ ] Automated build, lint, typecheck, unit, and integration tests pass with exact command logs (no skipped/disabled tests).
- [ ] API contract and DB migration rules respected (no edited historical migrations; no undocumented breaking changes).
- [ ] Technical assumptions/decisions recorded in `docs/adr/` or `docs/approvals/`.
- [ ] Defects logged, linked to PRs, and verified with regression tests.

### 5. Sprint Review, Release & Retrospective
1. Copy `.aidlc/templates/sprint-review-retro-template.md` into `.aidlc/artifacts/sprint-N/review-retro.md`.
2. Record **only verified facts** (merged PRs, test counts, pass/fail logs, open bugs — mark unknown items `UNVERIFIED` / `NOT RUN`).
3. Capture concrete action items to enforce at the start of the next sprint.

---

## Gate
- **No Sprint N+1 feature coding** until Sprint N's shared migration (`Vn+1`) and contract freeze are approved (when schema/API changes exist).
- **No production release** at Sprint 3 (or any sprint) without passing `03-verification` and `04-operation` approval gates.
