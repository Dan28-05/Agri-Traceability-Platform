# 03 — Verification / Evidence

- Preflight environment, then execute relevant build/test commands; record actual command, exit code and date.
- Check API baseline/candidate when applicable; report limits of static OpenAPI comparison.
- Compare migration history with base branch, review destructive SQL on new migrations.
- Check authz, input validation, injection, secret exposure, dependency risk and error handling.
- Inspect unrelated file changes; verify acceptance criteria and regression coverage.
- Optional: independent multi-agent review; not automatic without tool support.
- Write `.aidlc/artifacts/<slug>/review-report.md` and request human approval.

A failing or unconfigured mandatory check blocks promotion. Never report tests 'PASS' when not executed.
