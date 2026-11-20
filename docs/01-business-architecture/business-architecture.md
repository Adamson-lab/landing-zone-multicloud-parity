# Business architecture

## Strategic alignment
| Enterprise goal (assumed) | How this project serves it | Measure |
|---|---|---|
| Reduce regulatory and audit risk | One guardrail intent set with traceable control mapping | Evidence requests answered from one source |
| Increase delivery speed | Governed container vending in one request format | Lead time from request to usable container |
| Control cloud spend | Mandatory cost metadata and budgets at creation | Share of spend attributable to an owner |
| Preserve strategic options (M&A, vendor leverage) | Documented parity and exit analysis | Time to onboard an acquired estate |

## Stakeholders and concerns
| Stakeholder | Primary concern | Influence | Interest |
|---|---|---|---|
| CIO / CTO | Cost, delivery speed, strategic risk | High | High |
| CISO | Consistent preventive control, evidence | High | High |
| CFO / FinOps | Spend attribution and predictability | High | Medium |
| Cloud Center of Excellence | Maintainability, adoption | Medium | High |
| Workload teams | Speed, low friction, clear exceptions | Medium | High |
| Internal audit and regulators | Demonstrable control and residency | High | Medium |
| Cloud providers | Account relationship | Low | Medium |

## Capability map
See view D03 in the architecture views. Capabilities are grouped into Govern, Provision, Secure, Operate and Finance. Investment priority in the pilot: Policy and guardrails, Container vending, Audit logging, Drift detection. Deferred: automated decommissioning, cost anomaly response.

## Value stream: "Request to governed workload"
| Stage | Today (assumed) | Target | Pain removed |
|---|---|---|---|
| Request | Ticket, free text | YAML request via pull request | Missing metadata |
| Validate | Manual review | Automated schema and rule checks | Review delay |
| Approve | Email | Pull request approval, CODEOWNERS | Lost approvals |
| Provision | Console steps per cloud | Pipeline applies baseline | Inconsistent baseline |
| Onboard | Ad hoc | Standard onboarding guide | Rework |

## Operating model summary
- **Platform team (about 3 engineers):** owns catalogue, modules, pipelines.
- **CCoE lead:** owns standards and exception decisions below platform scope.
- **Architecture Review Board:** decides platform-wide guardrails.
- **CISO:** accepts residual risk above medium, with expiry.
- **Workload teams:** consume containers, own what runs inside them.

Details in [governance](../12-governance/governance.md).

## RACI
| Activity | Platform | CCoE | Security | FinOps | Workload | ARB |
|---|---|---|---|---|---|---|
| Maintain guardrail catalogue | R | A | C | C | I | C |
| Approve new platform guardrail | C | R | C | C | I | A |
| Operate vending pipeline | R/A | C | I | I | I | I |
| Grant exception (single workload) | C | A | C | I | R | I |
| Accept risk above medium | I | C | R | I | I | A |
| Monitor parity score | R | A | C | I | I | I |
| Budget thresholds | C | I | I | A/R | C | I |

R responsible, A accountable, C consulted, I informed.

## KPIs and targets (proposed, not achieved results)
| KPI | Baseline | Proposed target | Source of truth |
|---|---|---|---|
| Parity score (weighted) per cloud | Measured at pilot start | Improve each quarter, no cloud below agreed floor | `scripts/parity_score.py` |
| Critical guardrails rated `partial` or `custom` | From catalogue | Reduce with funded work items | Parity matrix |
| Containers created outside pipeline | Measured at pilot start | Trend to zero | Cloud audit logs |
| Open policy exceptions past expiry | 0 allowed | 0 | Exception register |
| Median request-to-ready time | Measured at pilot start | Agreed with workload teams | Pipeline timestamps |
