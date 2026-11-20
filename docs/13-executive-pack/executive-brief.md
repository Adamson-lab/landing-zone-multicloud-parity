# Executive brief: multicloud governance parity

**Decision requested:** approve a sandbox pilot of the guardrail catalogue and parity reporting (audit mode only), and name an accountable owner.

## Situation
Three clouds, three baselines. The same control question has three different answers and costs three evidence efforts.

## Options
| Option | What it means | Advantages | Disadvantages | Risk |
|---|---|---|---|---|
| A. Do nothing | Keep three bespoke baselines | No new spend | Drift grows; audit effort stays high; M&A onboarding is slow | Rising |
| B. Minimal | Documentation and manual reviews only | Low cost | No enforcement, no measurement | Medium |
| C. **Recommended** | Catalogue, native enforcement per cloud, plan checks, one vending format, parity score | Measurable, auditable, staged | Needs a small platform team and discipline | Managed through staging |
| D. Ambitious | Abstraction layer hiding the clouds behind one API | Uniform developer experience | Heavy build, lowest-common-denominator controls, new product to operate | High |

## Why C
It delivers the measurable outcome (comparable control and evidence) without betting the estate on an abstraction layer, and it is reversible at each stage. The reasoning is recorded in ADR 0001 and ADR 0002.

## What success looks like at the pilot gate
- Parity ratings reviewed and agreed by security.
- Guardrails running in audit mode in a sandbox on all three clouds with a compliance view.
- Baselines for provisioning time and audit effort captured so that benefits can be measured, not asserted.

## Stop criteria
Stop or re-scope if the pilot cannot measure a baseline, if audit-mode findings show the estate cannot adopt the guardrails without disproportionate rework, or if platform capacity cannot be assigned.

## Cost
See the cost model. Figures there are placeholders; the cost case must use real rates. The dominant cost is people, so the case should be framed around avoided effort and risk.

## Top risks
Unreviewed parity ratings, a badly staged policy, identity provider concentration, and team capacity (see risk register).
