# Multi-agent / Independent Review

Separate reviewers when supported: architecture, security and regression/testing. Each reviewer receives scope, changed diff, specs and real test outputs. Do **not** let reviewers invent tests or silently amend source.

Review prompts:
- Architecture: layering, duplicate implementations, performance and compatibility.
- Security: authn/authz, input handling, secrets, data protection and dependency risk.
- QA: boundaries, negative paths, API/DB migration changes and test adequacy.

Aggregate independent findings with file/line evidence. Resolve disagreements with evidence and human decision. If the tool has no agent subprocess capability, use a single reviewer checklist and mark as **single-agent review**.
