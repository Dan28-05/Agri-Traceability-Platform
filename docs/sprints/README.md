# Sprint Delivery Roadmap (Template Placeholder)

> **Status:** PLACEHOLDER — Replace with verified project sprint schedules and goals before starting implementation. Follow `.aidlc/lifecycles/05-sprint-delivery.md`.

## Sprint Overview

| Sprint | File | Focus | Target Window | Status |
|---|---|---|---|---|
| **Sprint 1** | [`sprint-1.md`](sprint-1.md) | Core Vertical Slice (MVP Foundation) | `<YYYY-MM-DD → YYYY-MM-DD>` | `DRAFT` |
| **Sprint 2** | [`sprint-2.md`](sprint-2.md) | Feature Expansion & Integration | `<YYYY-MM-DD → YYYY-MM-DD>` | `DRAFT` |
| **Sprint 3** | [`sprint-3.md`](sprint-3.md) | Hardening, NFRs & Release Readiness | `<YYYY-MM-DD → YYYY-MM-DD>` | `DRAFT` |

## Cross-Sprint Guardrails
1. **Immutable Migrations:** Once `V1__*` (Sprint 1) or `V2__*` (Sprint 2) is merged, never edit it — create a new versioned migration under a single designated owner.
2. **Contract Freeze First:** Freeze `docs/api/sprintN-contract.md` (or OpenAPI spec) before Backend & Frontend split into parallel branches.
3. **Definition of Done (DoD):** Every completed story requires PR review, green automated checks, server-side rule enforcement, synced docs/contracts, and linked test evidence.
4. **Honest Evidence:** Never claim `PASS` without exact command output; mark unexecuted checks `NOT RUN` or `NOT CONFIGURED`.
