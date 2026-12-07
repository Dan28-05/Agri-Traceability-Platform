# Architecture Rules

- Existing architecture is a constraint until verified and approved change is proposed.
- Keep module boundaries, layering and dependency direction. Do not create new frameworks or duplicate existing services without reason.
- Prefer additive, reversible changes; avoid broad renames, repository-wide formatting and speculative rewrites.
- Public API, event schemas, queue contracts, persisted data and config keys are compatibility surfaces.
- Document architectural changes with ADR including options, risks, migration strategy, verification and reversal.
- For greenfield, select minimal architecture aligned with documented requirements; do not impose microservices by default.
- Never claim 'modular monolith', 'CQRS' or another pattern is present without source evidence.
