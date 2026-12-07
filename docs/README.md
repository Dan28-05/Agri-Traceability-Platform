# Documentation Index

`docs/` holds project-specific **verified, approved** knowledge. These files initially contain prompts/placeholders, not system facts. Before writing architecture claims, inspect source, configuration, migrations, OpenAPI and existing CI. Mark hypotheses `UNVERIFIED` and do not invent database tables or endpoints.

| Area | Purpose |
|---|---|
| `requirements/` | PRD, functional / non-functional needs |
| `sprints/` | Sprint 1, 2, 3 roadmap, plans, contracts & DoD checklists |
| `architecture/` | system overview, diagrams, database model, patterns |
| `api/` | API surface and contract policy |
| `adr/` | accepted architecture decisions |
| `development/` | setup, coding, tests, contributing |
| `deployment/` | environments, deployment, rollback |
| `security/` | threat model, authentication/authorization |
| `approvals/` | review decisions and who approved (no secrets) |

Feature drafts live in `.aidlc/artifacts/`, **not** in final project documentation until verified and approved. Keep `docs/` updated whenever code changes affect the corresponding area.
