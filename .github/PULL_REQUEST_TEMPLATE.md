## What changed and why

## Type
- [ ] Catalogue / rating change
- [ ] Module change
- [ ] Policy (Rego) change
- [ ] Documentation or diagram
- [ ] Vending request or contract

## Risk and blast radius
Which clouds and scopes could be affected? Is a deny introduced or widened?

## Rollout and rollback
Audit mode first? Rollback steps (see RB-02):

## Evidence
- [ ] `make test` output attached or CI green
- [ ] Ratings changed? Evidence link:
- [ ] ADR added or updated (required for guardrail, interface or operating-model changes)
- [ ] Generated docs regenerated (`make docs`)
- [ ] No secrets, real account IDs or tenant IDs
