# ADR 0004: Use AWS Control Tower as the foundation and extend with Terraform

- **Status:** Accepted
- **Date:** 2026-11-20
- **Deciders:** Architecture Review Board (proposed)

## Context

Control Tower provides a managed landing zone: Security OU with Log Archive and Audit accounts, account enrolment, and managed controls. Building the same from scratch duplicates a supported service.

## Decision drivers

- Reduce undifferentiated platform work
- Keep ability to add guardrails Control Tower does not provide
- Avoid fighting the managed service

## Options considered

| Option | Assessment |
|---|---|
| Fully custom AWS landing zone | Maximum control, highest toil, no vendor-managed updates |
| Control Tower only | Simplest, but cannot cover every catalogue guardrail |
| Control Tower plus Terraform extensions (chosen) | Two mechanisms to coordinate |

## Decision

Adopt Control Tower for the foundation and enrolment. Add the SCPs in `aws-org-baseline` at OU level for guardrails it does not cover.

## Consequences

- Custom SCPs must not alter Control Tower managed policies or roles; the exempt-principal list includes Control Tower roles
- SCP limits apply (size and attachments per target), so policies are grouped and size-checked in CI
- Control Tower home region and supported-region choices are hard to change later; decide before enrolment

## Reversibility

Two-way for extensions; the Control Tower choice is expensive to reverse.
