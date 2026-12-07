# Security Hardening Checklist

- [ ] No credentials/tokens in source, logs, artifacts or PR description
- [ ] Input validation at boundaries; safe DB queries
- [ ] Server authorization enforced, including object-level access
- [ ] Safe authentication/session/token handling
- [ ] Privacy requirements and safe error messages
- [ ] Dependency provenance and known vulnerabilities reviewed
- [ ] API abuse protection and rate limits where relevant
- [ ] Sensitive operations produce auditable events without exposing secrets
- [ ] Threat model updated for high-risk changes

Record evidence and unverified areas. A checked box without a concrete test/review is not proof of security.
