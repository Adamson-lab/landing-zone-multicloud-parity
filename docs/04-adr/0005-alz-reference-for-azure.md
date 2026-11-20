# ADR 0005: Follow the Azure Landing Zone management group model

- **Status:** Accepted
- **Date:** 2026-11-20
- **Deciders:** Architecture Review Board (proposed)

## Context

Azure governance is policy-driven and inherits down management groups. The Azure Landing Zone reference architecture is the widely adopted starting hierarchy (Platform, Landing Zones, Sandbox, Decommissioned).

## Decision drivers

- Use a recognised hierarchy auditors and partners understand
- Policy inheritance by archetype
- Avoid flat subscription sprawl

## Options considered

| Option | Assessment |
|---|---|
| Flat subscription estate | Policy cannot be scoped by archetype; hard to govern at scale |
| Deep custom hierarchy | Hits depth limits and complicates inheritance |
| ALZ-style hierarchy (chosen) | Needs discipline to keep depth shallow |

## Decision

Create the intermediate root with Platform (identity, management, connectivity), Landing Zones (corp, online), Sandbox and Decommissioned groups.

## Consequences

- Policy assignment names have length limits; naming standard accounts for this
- Management group depth limits apply; keep the tree shallow and verify current limits

## Reversibility

Two-way, but moving subscriptions between groups changes inherited policy, so test first.
