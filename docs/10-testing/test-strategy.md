# Test strategy and validation status

## Test pyramid for a governance repository
| Level | What it proves | Tooling | Status |
|---|---|---|---|
| Unit: data and logic | Catalogue valid, scoring correct, vending rules, cost model | pytest | 27 tests passing |
| Unit: policy | Rego tag and region policies behave as specified | `opa test` | 16 tests passing |
| Static: IaC | Formatting; syntax | `tofu fmt -check` | Passing |
| Static: IaC logic without providers | Shared contract validates and evaluates | `tofu validate`, `tofu console` | Passing |
| Rendering: policy documents | SCP JSON renders, within size limit, valid structure | `scripts/render_scps.sh` | Passing (3 SCPs) |
| Static: docs | Generated docs in sync; diagrams parse | `build_docs.py --check`, `check_mermaid.mjs` | Passing |
| Integration: provider schemas | Azure and GCP modules valid against provider schemas | `tofu validate` with providers | **Not run here** (needs provider download) |
| Integration: live sandbox | Policies apply and behave in real tenants | Sandbox organization, audit mode | **Not run** |
| Negative testing in cloud | Denied actions are denied; allowed actions pass | Scripted calls per guardrail | **Not run** |
| Resilience | Break-glass, rollback, drift detection work | Drills (RB-02, RB-03, RB-04) | **Not run** |

## What the passing tests do and do not prove
They prove the logic you control: the catalogue is well-formed, scoring math is right, vending business rules hold, plan checks flag what they should, and the SCP text is structurally valid and within size limits. They do **not** prove provider behaviour. A policy can be syntactically valid and still behave differently from intent in a real tenant (for example, global service exemptions in the AWS region deny). Sandbox testing is therefore a gate, not a formality.

## Planned live-tenant test cases
| ID | Guardrail | Action | Expected |
|---|---|---|---|
| LT-01 | GR-001 | Create a bucket/storage account/bucket in a disallowed region | Denied on each cloud |
| LT-02 | GR-002 | Attempt to leave the organization from a member account (AWS) | Denied |
| LT-03 | GR-004 | Attempt to stop the organization trail from a member account | Denied |
| LT-04 | GR-006 | Attempt to make storage public | Denied or blocked |
| LT-05 | GR-009 | Launch a VM with a public IP | Denied |
| LT-06 | GR-010 | Create a service account key (GCP) or IAM user (AWS) | Denied |
| LT-07 | GR-011 | Launch an instance without IMDSv2 required | Denied |
| LT-08 | GR-013 | Create an untagged resource | Denied on Azure; flagged by plan check on AWS and GCP |
| LT-09 | GR-024 | Deploy to a region outside the jurisdiction | Denied |
| LT-10 | All | Exempt platform role performs a baseline change | Allowed |

Each test records the command, the response, and a sanitised screenshot or log in `evidence/`.

## Policy test design
Rego tests cover compliant input, each missing key, invalid enumerations, destroy actions, null attributes and untracked types. Boundary cases (null tags, normalised Azure locations, GCP multi-region values) are included because they are common sources of false results.

## Acceptance criteria for moving from Tier 2 to Tier 3
1. Modules validate against provider schemas.
2. LT-01 to LT-10 pass in a sandbox on all three clouds, or deviations are documented with ratings updated.
3. A rollback drill (RB-02) completed.
4. A break-glass test (RB-03) completed.
5. Parity ratings re-reviewed using the observed behaviour.

## Test data
All fixtures are synthetic. No real identifiers appear in tests.

## Reproduce
```
make test
```
