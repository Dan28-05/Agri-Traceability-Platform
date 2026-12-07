# 02 — Construction / Small Safe Changes

1. Start on an isolated Git branch; list intended files and consumers.
2. Create failing tests where practical (RED), implement smallest useful change (GREEN), refactor safely.
3. Follow verified conventions and manifests of the project's actual tech stack; no invented package/framework assumptions.
4. For database evolution use expand/contract with staged rollout; **do not run migrations** or touch production.
5. For API changes preserve old contracts or introduce versioned additions with approval.
6. Review diffs frequently and keep out-of-scope changes out of the PR.
7. Update draft artifacts; request separate approval if work deviates from agreed scope.

## Exit
Code plus tests exist; no claim of readiness until Verification has real evidence.
