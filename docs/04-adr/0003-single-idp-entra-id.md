# ADR 0003: One enterprise identity provider (Entra ID) federated to all clouds

- **Status:** Accepted (assumes Entra ID is already the workforce authority)
- **Date:** 2026-11-20
- **Deciders:** Architecture Review Board (proposed)

## Context

Humans need access to three clouds. Separate identity stores per cloud multiply joiner-mover-leaver risk and MFA policy drift.

## Decision drivers

- One place for joiner, mover, leaver
- Consistent MFA and conditional access
- No static human credentials

## Options considered

| Option | Assessment |
|---|---|
| Per-cloud identity stores | Three lifecycles to govern; highest drift risk |
| A different enterprise IdP | Valid, but adds a migration if Entra ID is already authoritative |
| Entra ID federated to IAM Identity Center, Azure RBAC and GCP Workforce Identity Federation (chosen) | Concentration on one IdP |

## Decision

Federate all human access from Entra ID. Provision groups with SCIM. Require MFA at the IdP.

## Consequences

- Identity provider outage degrades human access to all clouds, so tested break-glass accounts are mandatory (runbook, risk R-03)
- Workload identities still need cloud-native federation (OIDC) and are governed separately

## Reversibility

One-way-ish door in practice (identity migrations are expensive). Revisit only on a strategic IdP change.
