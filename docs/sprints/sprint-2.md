# Sprint 2 — Feature Expansion & Integration

Status: DRAFT / PLACEHOLDER — Owner: `<owner>` — Dates: `<YYYY-MM-DD → YYYY-MM-DD>`

## 1. Sprint Goal
Expand the MVP with secondary business workflows, edge-case rules, external integrations, and full regression coverage without breaking Sprint 1 contracts.

## 2. Pre-Sprint 2 Alignment Checklist
- [ ] Sprint 1 P0/P1 bugs closed or formally deferred
- [ ] Sprint 1 Retrospective action items applied (branch protection, bug workflow, contract sync)
- [ ] Consolidated `V2__*` migration frozen under **one designated owner** (never modify `V1__*`)
- [ ] `docs/api/sprint2-contract.md` frozen and synced across BE & FE before parallel branches start

## 3. Planned Scope
| ID | Story / Task | Owner | Acceptance Criteria | Status |
|---|---|---|---|---|
| S2-01 | Consolidated `V2__*` schema extension & shared infra | | Clean migration on fresh & S1 databases | TODO |
| S2-02 | Secondary workflows, quotas, state transitions | | Business invariants enforced server-side + IT coverage | TODO |
| S2-03 | External integrations, notifications, import/export | | Failure handling & retry/idempotency verified | TODO |
| S2-04 | Regression & API/E2E test expansion | | Sprint 1 + Sprint 2 suites green | TODO |

## 4. Explicit Out-of-Scope
- Production load/security hardening, DR/backup drills, and final launch cutover (deferred to Sprint 3).

## 5. Exit Gate (DoD & Review)
- [ ] Zero regressions on Sprint 1 contracts and tests
- [ ] All S2 stories reviewed via PR with green CI
- [ ] Sprint 2 Review & Retrospective recorded in `.aidlc/artifacts/sprint-2/review-retro.md`
