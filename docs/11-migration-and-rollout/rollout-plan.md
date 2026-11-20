# Migration and rollout plan

## Principles
Observe before enforce. Smallest scope first. Every phase has entry and exit criteria and a rollback.

## Phases
| Phase | Scope | Entry criteria | Exit criteria | Rollback |
|---|---|---|---|---|
| 0 Pilot setup | Sandbox organizations or sandbox OU/MG/folder on each cloud | Sponsor approval; owner named | Catalogue ratings reviewed; baselines for lead time and audit effort captured | None needed |
| 1 Audit mode | Policies observing, no denials where supported | Phase 0 exit; sandbox access | Compliance views reviewed; false positives resolved; LT tests run | Remove assignments |
| 2 Sandbox enforcement | Deny policies on sandbox scopes | Phase 1 exit | LT-01 to LT-10 pass; no unexplained denials for 2 weeks | RB-02 rollback |
| 3 Non-production enforcement | Non-prod scopes | Phase 2 exit; exception route live | Denial rate understood; exceptions within policy | RB-02 |
| 4 Production enforcement | Production scopes, OU by OU | Phase 3 exit; ARB approval; comms sent | Stable for one business cycle | RB-02, RB-06 |
| 5 Vending cut-over | New containers only via pipeline | Phase 3 exit | Share created outside pipeline trends to zero | Re-open manual route with approval |
| 6 Brownfield onboarding | Existing containers | Inventory complete | Containers moved or exceptions recorded | Per container |

## Brownfield onboarding (existing estates)
1. Inventory containers per cloud (owner, cost center, data class, region).
2. Classify: compliant now, compliant after tagging, needs remediation, needs exception.
3. Move compliant containers under governed OUs, management groups and folders.
4. Remediate in waves by risk; record exceptions with expiry.
5. Close the old manual request route after a communicated date.

## M&A onboarding
Start from the catalogue: rate the acquired estate against the 24 guardrails (a one-day exercise per cloud), produce the gap list, agree interim exceptions with the CISO, then onboard using the brownfield steps. Identity consolidation (tenant and IdP) is the long pole and is planned separately.

## Coexistence
During phases 1 to 4 some scopes are governed and some are not. Dashboards must show governed scope explicitly so the parity score is not read as an estate-wide claim.

## Communication
Announce each enforcement date at least two weeks ahead, name the exception route, and publish known impacts. Provide a support channel during the first week of each enforcement phase.

## Training and adoption
Workload teams: one-page guide to the request format, tags and exceptions. Platform team: runbook rehearsals (RB-02, RB-03, RB-06).

## Rollout risks
Mass-deny (R-02), capacity (R-06), exception creep (R-09). See the risk register.
