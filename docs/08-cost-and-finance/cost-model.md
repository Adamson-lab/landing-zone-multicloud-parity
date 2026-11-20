# Cost model

**Status: structure with placeholder inputs. No figure in this document is a real price or a forecast.** Replace the inputs in `cost-inputs.example.yaml` with negotiated rates and measured volumes, then run `python3 scripts/cost_model.py <your-file>`.

## Model
```
total per month = sum over clouds [ containers x per-container baseline cost ]
                + log ingest cost + cumulative log storage cost
                + fixed platform tooling
                + platform team cost / 12
```
Per-container baseline covers security tooling, policy and configuration evaluation, and budget and backup baselines. Log cost uses measured control-plane log volume per container, retention months and per-cloud unit prices.

## Cost drivers
| Driver | Behaviour | Lever |
|---|---|---|
| Platform team | Largest fixed cost at small scale | Automation, self-service vending, clear ownership |
| Security tooling per container | Scales linearly with containers | Tier by data classification; do not enable everything everywhere |
| Audit log volume | Scales with containers and chosen log categories | Enable data-access logs by classification, tier storage |
| Log ingest pricing | Differs by cloud and destination | Choose destinations deliberately; compare in the model |
| Fixed tooling (runners, SIEM share) | Step costs | Right-size, share with other platform teams |

## What the structure implies (conditional on the inputs)
- With any realistic team size, **people cost dominates at small scale**, so per-container platform cost falls as containers grow (shown by the unit tests, not by a claim about real prices).
- The business case for the platform therefore should not be argued from the cloud bill. It should be argued from avoided audit effort, provisioning lead time, risk reduction and the cost of inconsistent governance. Those need measured baselines from the organization.
- Log volume sensitivity is modest in the placeholder scenario; test it with real volumes because logging can become a top-three cost on some clouds.

## Unit economics definitions
- **Platform cost per container per month** = total platform cost / active containers.
- **Governed-spend ratio** = spend in containers with all four mandatory tags / total spend.
- **Provisioning cost per container** = platform team time per vending request x loaded rate (measure from pipeline timestamps and time tracking).

## Showback and chargeback
Mandatory tags (`owner`, `cost-center`, `environment`, `data-classification`) are the allocation keys. Each cloud's native billing export is joined on `cost-center`. Allocation of the platform's own cost across cost centers is a policy decision for finance (equal split, proportional to containers, or proportional to spend).

## Cost of downtime versus cost of resilience (method)
For each critical dependency in view D11, estimate: probability and duration of outage, business impact per hour, and the cost of the mitigation (for example tested break-glass, redundant CI runners). Invest where expected loss exceeds mitigation cost. Inputs must come from the business impact analysis, not from this repository.

## Scenario output with placeholder inputs
See `evidence/cost-model-output.txt`. It is labelled ILLUSTRATIVE by the tool itself.

## Commercial notes
- Commitment discounts mostly apply to workloads, not to this platform's small footprint; the platform's main commercial lever is enterprise agreement alignment across clouds.
- Exit costs are discussed in the compliance and exit analysis.
