# Sprint 1 — Core Vertical Slice (MVP Foundation)

Status: DRAFT / PLACEHOLDER — Owner: `<owner>` — Dates: `<YYYY-MM-DD → YYYY-MM-DD>`

## 1. Sprint Goal
Deliver a working end-to-end vertical slice of the core domain (schema `V1`, authentication/RBAC foundation, primary user flow, and automated CI baseline).

## 2. Entry Checklist (Initialization & Inception)
- [ ] Mode confirmed (`greenfield` or `brownfield`) in `.aidlc/config.yaml`
- [ ] Native build/test commands verified in `docs/development/testing-guide.md` (and `contracts` in `.aidlc/tooling.json` if used)
- [ ] Core PRD & architecture boundaries reviewed (`docs/requirements/PRD.md`, `docs/architecture/system-overview.md`)
- [ ] `V1__*` baseline schema & `docs/api/sprint1-contract.md` reviewed and approved

## 3. Planned Scope
| ID | Story / Task | Owner | Acceptance Criteria | Status |
|---|---|---|---|---|
| S1-01 | Project bootstrap, CI pipeline & test harness | | Build & test run cleanly in CI | TODO |
| S1-02 | Baseline schema (`V1__*`) & auth/RBAC skeleton | | Auth & role checks enforced server-side | TODO |
| S1-03 | Primary core vertical slice (BE + FE) | | End-to-end happy path & key error cases verified | TODO |

## 4. Explicit Out-of-Scope
- Secondary workflows, non-critical integrations, and advanced optimizations (deferred to Sprint 2–3).

## 5. Exit Gate (DoD & Review)
- [ ] All S1 stories pass unit/integration/lint/build checks with recorded command output
- [ ] `docs/api/sprint1-contract.md` matches shipped code
- [ ] Sprint 1 Review & Retrospective recorded in `.aidlc/artifacts/sprint-1/review-retro.md`
