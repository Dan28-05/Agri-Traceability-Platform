# Coding Standards

- Follow conventions that **actually exist** in the target codebase; otherwise document a proposal for review.
- Use meaningful names, small functions, clear errors and deterministic tests. Do not hide exceptions or downgrade lint rules to make CI pass.
- Prefer tests before or alongside implementation; do not change old test expectations merely to hide regressions.
- Avoid adding dependencies unless benefits, licensing and security are reviewed and explicitly approved.
- Keep generated files, build outputs, secrets and local caches out of commits.
- For public contracts and database schema, preserve backward compatibility or go through approval gates.
- Explain deviations from standard in a review report.
