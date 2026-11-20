# ADR 0007: Use Terraform-compatible HCL (OpenTofu or Terraform)

- **Status:** Accepted
- **Date:** 2026-11-20
- **Deciders:** Architecture Review Board (proposed)

## Context

One IaC language across three providers reduces skills fragmentation. Terraform's licence changed to a source-available licence in 2023 and OpenTofu is a community fork under an open-source licence, so tool choice has a procurement and risk dimension.

## Decision drivers

- Single language for three clouds
- Avoid vendor licensing lock-in on the tool
- Large module ecosystem

## Options considered

| Option | Assessment |
|---|---|
| Cloud-native IaC per cloud (CloudFormation, Bicep, Deployment Manager) | Three languages and skill sets |
| Pulumi | Strong option; general-purpose languages, but a different ecosystem and state model |
| HCL compatible with OpenTofu and Terraform (chosen) | Keep code free of tool-specific features |

## Decision

Write HCL that runs on both tools. CI uses OpenTofu by default; the tool is a variable.

## Consequences

- Provider versions are pinned with compatible ranges
- Tool-specific features are avoided to preserve portability

## Reversibility

Two-way door while code stays tool-neutral.
