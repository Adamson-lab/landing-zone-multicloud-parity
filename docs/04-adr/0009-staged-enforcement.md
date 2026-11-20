# ADR 0009: Audit mode before deny mode

- **Status:** Accepted
- **Date:** 2026-11-20
- **Deciders:** Architecture Review Board (proposed)

## Context

A wrong deny policy at a high scope can block every deployment. The three clouds differ in dry-run support: Azure Policy supports non-enforcement mode, Google Organization Policy supports dry-run, and AWS service control policies have no dry-run mode.

## Decision drivers

- Avoid mass-denial incidents
- Honest handling of the AWS gap

## Options considered

| Option | Assessment |
|---|---|
| Immediate enforcement | Fast but unsafe |
| Audit first everywhere | Not possible on AWS SCPs |
| Audit where supported; staged attachment on AWS (chosen) | Different procedure per cloud |

## Decision

Azure: set `enforce=false`, review compliance, then enforce. GCP: use dry-run, then enforce. AWS: attach to the Sandbox OU first, analyse CloudTrail for would-be denies, then promote OU by OU.

## Consequences

- Rollout takes longer; this is intentional
- AWS carries residual risk because SCP effects cannot be previewed natively

## Reversibility

Two-way door.
