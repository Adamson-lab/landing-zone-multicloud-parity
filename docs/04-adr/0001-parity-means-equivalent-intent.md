# ADR 0001: Parity means equivalent intent, not identical mechanism

- **Status:** Accepted
- **Date:** 2026-11-20
- **Deciders:** Architecture Review Board (proposed)

## Context

The three clouds enforce governance with structurally different tools: service control policies attach to an AWS organization tree and only deny; Azure Policy evaluates resource properties at management group scope and can deny, audit, modify or deploy; Google Organization Policy applies named constraints down the folder tree. A single mechanism cannot be used on all three.

## Decision drivers

- Auditors and executives need a comparable statement of control across clouds
- Engineers need to use each cloud's strengths
- Gaps must be visible, not hidden

## Options considered

| Option | Assessment |
|---|---|
| Identical mechanism via an abstraction layer | Lowest common denominator, leaks provider specifics, adds a product to operate and a failure point |
| Per-cloud baselines with no shared model | Cheapest short term, but no comparable answer and governance drift |
| Equivalent intent with native mechanisms (chosen) | Comparable and honest; costs a catalogue to maintain |

## Decision

Define each guardrail's intent once in `catalogues/guardrail-catalogue.yaml` and map it to a native mechanism per cloud with a parity rating (full, partial, custom, n/a).

## Consequences

- Per-cloud code stays idiomatic and supportable by each cloud's specialists
- Parity gaps are explicit and can be funded or accepted
- The rating is a judgment, so review quality determines score quality

## Reversibility

Two-way door: the catalogue could later feed an abstraction layer if one proves worthwhile.
