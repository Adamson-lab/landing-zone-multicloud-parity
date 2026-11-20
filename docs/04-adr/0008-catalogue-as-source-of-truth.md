# ADR 0008: The guardrail catalogue is the source of truth; documentation is generated

- **Status:** Accepted
- **Date:** 2026-11-20
- **Deciders:** Architecture Review Board (proposed)

## Context

Hand-written parity documents go stale and contradict the code and each other.

## Decision drivers

- Docs cannot drift
- Reviewers see ratings change in a pull request diff

## Options considered

| Option | Assessment |
|---|---|
| Hand-written documentation | Drifts |
| Wiki | Not versioned or reviewed with the change |
| Generated from YAML with a CI staleness check (chosen) | Needs a small generator |

## Decision

Generate `docs/parity/parity-matrix.md` and the architecture views document from their sources and fail CI when they are stale.

## Consequences

- Ratings are reviewable data
- Generated files must not be edited by hand

## Reversibility

Two-way door.
