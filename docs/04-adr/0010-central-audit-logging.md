# ADR 0010: Central, access-restricted audit log stores per cloud feeding one lake

- **Status:** Accepted
- **Date:** 2026-11-20
- **Deciders:** Architecture Review Board (proposed)

## Context

Auditors and responders need complete, tamper-resistant control-plane logs. Workload owners must not be able to alter them.

## Decision drivers

- Integrity
- Cross-cloud investigation
- Retention and legal hold

## Options considered

| Option | Assessment |
|---|---|
| Per-container logs | Owner-modifiable, fragmented |
| One cloud as the log home for all | Cross-cloud egress cost and dependency |
| Per-cloud central stores plus normalised lake (chosen) | Normalisation work |

## Decision

Organization-level trail (AWS), diagnostic settings via policy (Azure) and an organization aggregated sink (GCP) deliver to protected destinations; a lake normalises them.

## Consequences

- Log destination availability becomes a critical dependency (risk R-05)
- Data access logs are high volume and are enabled by data classification, not globally

## Reversibility

Two-way door.
