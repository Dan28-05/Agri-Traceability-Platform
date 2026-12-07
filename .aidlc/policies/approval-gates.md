# Approval Gates (mandatory human decisions)

| Gate | Trigger | Evidence | Authorized decision |
|---|---|---|---|
| G0 Baseline | Brownfield first use | Inventory, existing failures, Git status | Approve plan |
| G1 Design | Before code edits | Spec, test plan, impact matrix | Approve scope |
| G2 API | Removed/changed routes, DTOs, statuses or auth semantics | OpenAPI diff, consumer analysis, versioning plan | Approve breaking strategy |
| G3 Database | Schema changes, migrations, data backfills | EF/SQL diff, compatibility, backup and rollback | Approve migration plan |
| G4 Security | Auth, secrets, privacy, payments or sensitive data | Threat model, tests, reviewer sign-off | Approve security-sensitive change |
| G5 Release | Before production merge/deploy | Test evidence, runbook, rollback, monitoring | Approve release |
| G6 Destructive | Delete files/data, drop table, force push, reset | Exact command, target, recovery plan | Explicit approval per action |

**STOP** if approval is missing; ask with concrete impact and alternatives. Never auto-assume a chat preference grants future approvals. Record approval in PR review or `docs/approvals/` without secrets/PII. CI cannot infer human intent from these policy texts; configure GitHub required reviews, CODEOWNERS, branch protection and relevant required checks.
