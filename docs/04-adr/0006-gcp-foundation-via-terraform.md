# ADR 0006: Build the GCP foundation with Terraform on the resource hierarchy

- **Status:** Accepted
- **Date:** 2026-11-20
- **Deciders:** Architecture Review Board (proposed)

## Context

Google Cloud has no single managed landing zone service equivalent to Control Tower. Public blueprints and toolkits exist but evolve independently.

## Decision drivers

- Parity of outcome with AWS and Azure
- Avoid hard coupling to a blueprint that changes shape
- Enable folder-level staged rollout

## Options considered

| Option | Assessment |
|---|---|
| Console setup wizard | Not repeatable or reviewable |
| Adopt a full public foundation blueprint wholesale | Fast start, but heavy and may conflict with the shared contract |
| Thin own module now, adopt blueprint modules selectively for project factory and networking later (chosen) | Own code to maintain |

## Decision

Manage folders, organization policy constraints and the organization audit sink in `gcp-org-baseline`.

## Consequences

- Organization policy dry-run mode is not yet implemented in the module (roadmap)
- Project creation should move to a project factory module when volume grows

## Reversibility

Two-way door.
