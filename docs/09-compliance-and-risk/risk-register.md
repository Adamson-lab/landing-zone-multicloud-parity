# Risk register

Likelihood and impact: L/M/H. Residual is after the listed mitigation. Owners are roles.

| ID | Risk | L | I | Mitigation | Residual | Owner |
|---|---|---|---|---|---|---|
| R-01 | Parity score trusted while ratings are unreviewed or optimistic | M | H | Ratings reviewed by security in pull request, evidence links, quarterly re-rating (RB-10) | M | CCoE lead |
| R-02 | Mass-deny incident from a poorly staged policy | M | H | Staged rollout, sandbox first, rollback runbook, freeze process (ADR 0009) | M | Platform lead |
| R-03 | Identity provider outage blocks human access to all clouds | L | H | Tested break-glass per cloud, alerts on use, documented procedure | M | CISO |
| R-04 | Compromise of platform pipeline credentials | L | H | Federation, short-lived credentials, environment approvals, least privilege, monitoring | M | Platform lead |
| R-05 | Audit log destination failure creates evidence gap | L | H | Alerts within 15 minutes, buffered sources, gap analysis procedure (RB-07) | M | Security operations |
| R-06 | Platform team capacity (largest cost and key-person risk) | H | M | Documentation, automation, cross-training, second maintainer per module | M | CCoE lead |
| R-07 | Provider changes make a rating or mechanism obsolete | H | M | Quarterly review, provider release monitoring, catalogue-driven change | L | CCoE lead |
| R-08 | Custom SCPs conflict with Control Tower managed controls | M | M | Exempt Control Tower roles, test in sandbox OU, avoid editing managed policies | L | AWS platform owner |
| R-09 | Exceptions accumulate and silently re-open controls | M | M | Expiry, monthly review, narrowest scope, exception count KPI | L | CCoE lead |
| R-10 | Supply chain compromise of provider, module or CI action | L | H | Version pinning, lock files, dependency review, action allow-list | M | Platform lead |
| R-11 | Management account or tenant root misuse | L | H | Minimal use, hardware-key MFA, alerting, no workloads | M | CISO |
| R-12 | Regulatory scope changes (new residency or resilience rules) | M | M | Catalogue structure allows new guardrails; compliance liaison on the review board | L | Compliance |
| R-13 | Business case rejected because savings are asserted not measured | M | M | Capture baselines at pilot start; report measured KPIs | L | Programme sponsor |
| R-14 | Over-engineering relative to estate size | M | M | Pilot scope limited; decision gates; stop criteria | L | Programme sponsor |

## Failure mode view
See D11 (failure and dependency view) for the dependency-by-dependency response plan.

## Risk acceptance
Residual risk above medium requires CISO acceptance with an expiry date and is recorded in the exception register.
