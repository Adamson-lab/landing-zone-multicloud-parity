# Data residency and exit analysis

## Residency
| Question | Answer in this design |
|---|---|
| How are approved regions defined? | One shared contract (`shared-contract`) and one standards file for plan checks. They must match (RB-09) |
| Where is it enforced natively? | AWS region-deny SCP; Azure Allowed locations policy; GCP `gcp.resourceLocations` constraint |
| What is not covered? | Global services and some resource types are outside region constraints on all three clouds; regulated data must use services reviewed for residency |
| Stricter needs | Sovereign offerings on each cloud (see GR-024); separate decision per regulation |
| Who confirms legal adequacy? | Legal and compliance. This repository provides controls and evidence, not legal conclusions |

## Vendor concentration and exit
| Element | Portable across clouds? | Notes |
|---|---|---|
| Guardrail intents (catalogue) | Yes | Cloud-neutral by design |
| Native mechanisms (SCP, Policy, Org Policy) | No | Each must be recreated on a target cloud |
| Identity (Entra ID federation) | Yes if IdP stays independent | IdP itself is a concentration point (R-03) |
| Audit log lake | Mostly | Normalised schema keeps analytics portable; source formats differ |
| IaC language (HCL) | Partly | Syntax portable, provider resources are not |
| Tagging standard | Yes | Same keys everywhere |
| Vending request format | Yes | Cloud-neutral YAML; placement logic is per cloud |

## Exit scenarios
1. **Reduce footprint on one cloud:** catalogue marks guardrails with no equivalent elsewhere (`custom` or `n/a` cells), which are the cost of leaving. Retire the module, keep intents.
2. **Add a fourth cloud:** add a column to the catalogue and schema, rate every guardrail, build a module. The rating exercise itself shows the gap before any build.
3. **Full exit from a cloud:** workload migration dominates; the landing zone portion is small by comparison.

## Concentration indicators to track
- Share of critical guardrails with `full` parity on only one cloud.
- Share of workloads using provider-specific services without an exit plan.
- Single points of failure in view D11.
