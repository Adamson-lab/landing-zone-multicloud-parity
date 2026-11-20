# ADR 0002: Enforce with native controls; CI checks are a second layer

- **Status:** Accepted
- **Date:** 2026-11-20
- **Deciders:** Architecture Review Board (proposed)

## Context

Controls that run only in a pipeline can be bypassed through the console or API, and they stop working if the pipeline is down. Some clouds cannot enforce a requirement natively (for example mandatory labels on GCP).

## Decision drivers

- Enforcement must survive CI outages
- Console and API changes must also be governed
- Native gaps need a compensating control

## Options considered

| Option | Assessment |
|---|---|
| CI-only enforcement with OPA | Bypassable and pipeline-dependent |
| Native-only enforcement | Cannot express some requirements such as GCP label mandates |
| Native first, OPA on plans as second layer and compensating control (chosen) | Two layers to maintain, but defence in depth |

## Decision

Use SCPs, Azure Policy and Organization Policy as the preventive layer. Use Rego checks on Terraform plans for fast feedback and where native enforcement is absent.

## Consequences

- Enforcement continues if CI is unavailable
- Duplicated logic (for example regions) must be kept consistent through the shared contract
- Policy tests are required for the Rego layer

## Reversibility

Two-way door.
