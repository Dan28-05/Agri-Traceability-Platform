# 00 — Initialization / Brownfield Discovery

## Inputs
Repository, current Git status, build/CI scripts, runtime dependency manifests, existing documentation. Treat unverified docs as hypotheses.

## Steps
1. Identify project mode. Existing source => brownfield; ask before changing to greenfield.
2. Inventory modules, entry points, consumers, DB and integrations. Identify build/test commands from actual manifest.
3. Locate architecture boundaries, API contracts, migrations, secrets-handling mechanisms (never print secret values).
4. Record clean/dirty Git state; do not overwrite local modifications.
5. Baseline existing builds/tests with permission; distinguish pre-existing failures from regressions.
6. Confirm verified native build/test commands and `.aidlc/tooling.json` contract/migration paths; document missing coverage.
7. Produce a baseline report under `.aidlc/artifacts/<slug>/` and request approval for next phase.

## Gate
No application code changes at initialization unless the human explicitly changes scope.
