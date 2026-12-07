# API Contracts & Compatibility

Status: UNVERIFIED TEMPLATE

- Baseline OpenAPI must be obtained from an approved version of the application.
- Candidate OpenAPI must be generated from the code under review; never manually fabricate to satisfy a check.
- Static comparator checks are **partial**; include integration/consumer contract tests when possible.
- Breaking changes include removed routes/methods, required parameters, changed auth semantics, removed response fields and incompatible payload shapes.
- Additive changes can still alter client behavior; review status code changes and error formats.

## Current baseline
- File/version: <TBD>
- Generation command: <TBD>
- Owning reviewer: <TBD>
