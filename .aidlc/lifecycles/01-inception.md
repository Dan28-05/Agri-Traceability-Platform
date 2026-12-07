# 01 — Inception / Requirements & Design

## Required outputs
- `spec.md` (problem, users, acceptance criteria, dependencies, non-goals, alternative designs).
- `test-plan.md` (happy path, negative, security, regression and compatibility cases).
- Impact assessment: APIs, DB migrations, authorization, external services, performance, privacy.
- ADR proposal if crossing architectural boundaries.

## Gate
Get approval for scope and design before implementation. Changes affecting existing consumers need an explicit backward-compatibility strategy and rollback path.
