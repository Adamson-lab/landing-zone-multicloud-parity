# Changelog

Format follows Keep a Changelog; versions follow Semantic Versioning.

## [0.1.0] - 2026-11-20
### Added
- Guardrail catalogue (24 guardrails) with JSON Schema, parity scoring and coverage reporting
- Shared contract module and baseline modules for AWS (SCPs), Azure (management groups, policy) and GCP (folders, organization policy, audit sink)
- Rego policies for required tags and approved regions with 16 tests
- Vending request schema, business rules and placement resolver
- 12 architecture views (Mermaid), C4 workspace, 10 ADRs
- Business, requirements, security, operations, data, cost, risk, governance and executive documents
- CI workflow; disabled-by-default drift workflow

### Known limitations
- Azure and GCP modules not validated against provider schemas in the authoring environment
- No live-tenant testing yet
- Cost model uses placeholder inputs
