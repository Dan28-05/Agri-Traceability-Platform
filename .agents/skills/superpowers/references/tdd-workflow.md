# TDD Workflow

1. Read approved spec and acceptance criteria; inventory existing tests.
2. Confirm baseline failures before editing.
3. **RED:** add a focused test that fails for the missing behavior; document why.
4. **GREEN:** implement minimal code without breaking existing behavior.
5. **REFACTOR:** cleanup with tests passing; avoid unrelated formatting.
6. Run relevant unit/integration/contract/regression tests and record results.
7. Escalate if testing requires access to production resources or new dependency installation.

If TDD is infeasible, document why and agree on equivalent verification before implementation.
