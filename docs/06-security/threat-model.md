# Threat model (STRIDE)

## Scope and assets
The platform's own assets are higher value than any single workload because compromise affects every container.

| Asset | Why it matters |
|---|---|
| Platform pipeline credentials (federated roles/identities that apply baselines) | Can change guardrails across all containers |
| Guardrail catalogue and module code | Defines enforcement; tampering weakens every cloud |
| Management accounts, tenant root, organization admin | Sit above or outside most preventive controls |
| Enterprise IdP (Entra ID) | Single door to all three clouds |
| Central audit log stores | Evidence and detection |
| Terraform state | Contains resource identifiers and can contain sensitive values |
| Exception register | Weak governance here silently re-opens controls |

## Trust boundaries
1. Workload owner to platform control plane (owners must not alter guardrails).
2. CI system to cloud control planes (federated identity boundary).
3. Enterprise IdP to each cloud (federation boundary).
4. Cloud to log lake (integrity boundary).
5. Contributors to main branch (code review boundary).

Diagrams: D01, D04, D05, D06, D07 in the architecture views.

## Threats
| ID | STRIDE | Threat | Mitigation | Guardrails / controls | Residual |
|---|---|---|---|---|---|
| T-01 | Spoofing | Attacker obtains a human admin session via phishing | MFA at IdP, phishing-resistant methods for admins, conditional access, short sessions | GR-018, GR-003 | Medium |
| T-02 | Spoofing | Stolen long-lived cloud key used from outside | Deny key creation, federation for CI and humans, secret scanning | GR-010 | Low to medium (legacy keys) |
| T-03 | Tampering | Workload owner disables or redirects audit logging | Deny logging changes (SCP), org-level sinks, protected destination project | GR-004 | Medium on Azure (owner can remove settings unless denied) |
| T-04 | Tampering | Malicious or mistaken change to a guardrail module | Pull request review, CODEOWNERS, required checks, signed commits, environment approvals | Repo governance | Low |
| T-05 | Tampering | Compromised dependency (provider, module, GitHub Action) | Pin versions, lock files, dependency review, allow-list of actions, SBOM | Supply chain controls | Medium |
| T-06 | Repudiation | Disputed who changed a policy | Git history plus cloud audit logs, no shared accounts | GR-005 | Low |
| T-07 | Information disclosure | Public object storage exposes data | Block public access at account, policy and org level | GR-006 | Low |
| T-08 | Information disclosure | State file leaks identifiers or secrets | Encrypted remote state, access restricted to pipeline, no secrets in variables | State standard | Medium |
| T-09 | Information disclosure | Data stored outside approved jurisdictions | Region deny, residency controls, plan-time check | GR-001, GR-024 | Low to medium (global services) |
| T-10 | Denial of service | Bad deny policy blocks all deployments | Staged enforcement, sandbox first, rollback runbook | ADR 0009 | Medium on AWS (no dry-run) |
| T-11 | Denial of service | Identity provider outage | Tested break-glass accounts per cloud, alerts on use | GR-003, runbook | Medium |
| T-12 | Elevation of privilege | Subscription or project owner escalates to platform scope | Hierarchy-level denies, role design, privileged access management | GR-020, GR-002 | Medium |
| T-13 | Elevation of privilege | Management account or tenant root misuse bypasses controls | Minimal use, hardware-key MFA, alert on any sign-in, no workloads in management accounts | GR-003 | Medium to high (inherent) |
| T-14 | Elevation of privilege | Exception abused to keep a risky control off | Time-boxed exceptions with owner and expiry, monthly review | Governance | Medium |
| T-15 | Tampering | Parity ratings inflated to look compliant | Ratings reviewed in pull request by security, evidence links, periodic re-rating | ADR 0008 | Medium |

## Notes on inherent limits
- AWS service control policies do not apply to the organization management account. Keep it free of workloads and tightly restricted.
- Azure and Entra privileged roles sit partly outside the management group policy model; they need identity-side controls.
- GCP organization administrators can change organization policy; treat that role as break-glass.
- Native controls cover only supported resource types and services. Plan-time checks reduce but do not close that gap.

## Review
Revisit this model whenever a guardrail rating changes from `full`, a new cloud service is approved, or an incident occurs.
