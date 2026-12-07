---
name: superpowers
description: Apply a careful AI-assisted development workflow with specification-first planning, test-driven implementation, independent review, security checks, and approval gates. Use for feature work and refactoring in existing or new software projects.
---

# Superpowers — project-local workflow skill

> Custom project skill; **not a copy of the upstream `obra/superpowers` distribution**.

## Router

1. Start by reading repository `AGENTS.md`, `.aidlc/config.yaml` and approval policy.
2. New/existing code? Run **Initialization**. Existing source defaults to Brownfield mode.
3. Unclear requirement? Run **Inception**, write spec/test plan, request approval.
4. Approved change? Follow [TDD workflow](references/tdd-workflow.md) and scoped implementation.
5. Before merge, follow [multi-agent review](references/multi-agent-review.md) if separate agents are available, and [security hardening](references/security-hardening.md).
6. Execute safe checks with scripts; report real outputs and request release approval.

## Safety

Never run deployments, production migrations or destructive commands from this skill. `SKILL.md` only guides agents; it is not an enforcement boundary. A harness must support project-local skills for auto-discovery; otherwise explicitly instruct the agent to open this file.
