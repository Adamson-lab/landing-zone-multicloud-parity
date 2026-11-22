# Multicloud Landing Zone Parity Blueprint

**AWS Control Tower, Azure Landing Zone and GCP Foundation: one guardrail intent, three native implementations, a measurable parity score.**

![maturity](https://img.shields.io/badge/maturity-Tier%202%20design--validated-blue)
![license](https://img.shields.io/badge/license-MIT-green)

## 1. Executive summary

Enterprises running more than one cloud usually end up with three unrelated baselines. Controls drift apart, auditors see three answers to the same question, and nobody can say whether a workload on one cloud is as governed as on another. This repository treats **parity as an architecture problem**: define each guardrail's *intent* once in a machine-readable catalogue, map it to the native mechanism on each cloud, rate the match honestly (`full`, `partial`, `custom`, `n/a`), and compute a parity score that governance can track.

It does not pretend the three clouds are equivalent. AWS offers a managed landing zone service (Control Tower), Azure offers a reference architecture with accelerators, and Google Cloud offers blueprints and toolkits. The blueprint documents where that difference matters and what it costs.

## 2. Business context

| Item | Statement |
|---|---|
| Problem | Inconsistent governance across AWS, Azure and GCP raises audit effort, risk and onboarding time |
| Stakeholders | CIO/CTO, CISO, CFO/FinOps, Cloud Center of Excellence, workload teams, internal audit, regulators |
| Drivers | Regulatory evidence (GDPR residency, operational resilience), M&A integration, vendor leverage |
| Constraints | Native controls differ by cloud; platform team capacity; existing estates cannot be rebuilt |
| Success metrics (proposed targets) | Parity score reported monthly; time to provision a governed container; share of containers vending through the pipeline; open exceptions count |

## 3. Architecture at a glance

```mermaid
flowchart TB
  L1["Layer 1 Preventive: SCP, Azure Policy deny, Org Policy constraints"]
  L2["Layer 2 Baseline: logging, security tooling, budgets, backups at vending"]
  L3["Layer 3 Detective: Config, Policy compliance, SCC, Defender"]
  L4["Layer 4 Pipeline: OPA checks on every plan"]
  L5["Layer 5 Corrective: drift reports and remediation"]
  L1 --> L2 --> L3 --> L4 --> L5
```

Full set of 12 views: [docs/03-architecture-views/architecture-views.md](docs/03-architecture-views/architecture-views.md). C4 model: [diagrams/workspace.dsl](diagrams/workspace.dsl).

## 4. Key design decisions

| ADR | Decision | Rejected alternative |
|---|---|---|
| [0001](docs/04-adr/0001-parity-means-equivalent-intent.md) | Parity means equivalent intent, not identical mechanism | Lowest-common-denominator abstraction layer |
| [0002](docs/04-adr/0002-native-controls-first.md) | Enforce with native controls; use CI policy checks as a second layer | CI-only enforcement |
| [0003](docs/04-adr/0003-single-idp-entra-id.md) | One enterprise IdP (Entra ID) federated to all clouds | Per-cloud identity stores |
| [0004](docs/04-adr/0004-control-tower-and-aft-for-aws.md) | Use Control Tower as AWS foundation; extend with Terraform | Fully custom AWS landing zone |
| [0005](docs/04-adr/0005-alz-reference-for-azure.md) | Follow the Azure Landing Zone management group model | Flat subscription estate |
| [0006](docs/04-adr/0006-gcp-foundation-via-terraform.md) | Build the GCP foundation with Terraform on the resource hierarchy | Click-ops with console wizard |
| [0007](docs/04-adr/0007-opentofu-iac.md) | Terraform-compatible HCL (OpenTofu or Terraform) | Pulumi or cloud-native IaC per cloud |
| [0008](docs/04-adr/0008-catalogue-as-source-of-truth.md) | Guardrail catalogue is the source of truth; docs are generated | Hand-written documentation |
| [0009](docs/04-adr/0009-staged-enforcement.md) | Audit mode before deny mode | Immediate enforcement |
| [0010](docs/04-adr/0010-central-audit-logging.md) | Central, access-restricted audit log stores per cloud feeding one lake | Per-container log storage |

## 5. Scope

- **In scope:** hierarchy, preventive and detective guardrails, audit logging, tagging standard, region/residency controls, container vending contract, parity scoring, governance, cost model structure.
- **Out of scope:** workload networking hub design (a later project in the portfolio list), full SIEM build, application landing zones, on-premises integration.
- **Assumptions:** an enterprise Entra ID tenant exists; the organization already has an AWS Organization, an Azure tenant and a GCP organization; a platform team of about three engineers.

## 6. Technology stack and why

| Component | Choice | Why |
|---|---|---|
| IaC | OpenTofu / Terraform HCL | One language across three providers; large module ecosystem |
| Policy checks | Open Policy Agent (Rego) | Cloud-neutral, testable, runs on plan JSON |
| Catalogue | YAML + JSON Schema | Reviewable in pull requests, machine-checkable |
| Tooling | Python 3 | Scoring, vending rules, doc generation, cost model |
| Diagrams | Mermaid + Structurizr DSL | Render on GitHub; source stays editable |

## 7. Quick start (no cloud credentials needed)

```bash
git clone <this-repo> && cd landing-zone-multicloud-parity
pip install pyyaml jsonschema pytest
make test            # Python tests, OPA tests, SCP rendering, generated-doc sync
python3 scripts/parity_score.py            # see the parity score
python3 scripts/vend.py vending/examples/payments-api.yaml   # resolve a request
python3 scripts/cost_model.py              # structure of the run-cost model (placeholder inputs)
```

Requires: Python 3.10+, OpenTofu or Terraform, and `opa` for `make test`. Applying the modules to real tenants is described in [docs/07-operations/runbooks.md](docs/07-operations/runbooks.md).

## 8. Repository map

| Path | Content |
|---|---|
| `catalogues/` | Guardrail catalogue and its JSON Schema |
| `docs/` | Numbered documentation set (business to operations) |
| `diagrams/` | Mermaid sources and the C4 workspace |
| `infra/modules/` | Shared contract and one baseline module per cloud |
| `infra/environments/example/` | Example three-cloud composition |
| `policies/` | Rego policies, standards data and tests |
| `vending/` | Request schema and examples |
| `scripts/` | Scoring, vending, doc generation, cost model, SCP rendering |
| `evidence/` | Captured outputs of the checks |
| `principles-and-standards/` | Principles, tagging and naming standards |

## 9. Non-functional targets

| Quality | Target | How evidenced |
|---|---|---|
| Parity transparency | Every guardrail rated on every cloud | Schema validation in CI |
| Safe rollout | No deny policy without an audit-mode period | ADR 0009, runbook |
| Auditability | All control-plane logs centrally retained | Guardrails GR-004, GR-005 |
| Change control | No platform change outside pull request | Branch protection, CODEOWNERS |
| Reproducibility | Docs and scores regenerate from sources | `make docs-check` |

## 10. Cost, security, operations, testing

- Cost: [docs/08-cost-and-finance/cost-model.md](docs/08-cost-and-finance/cost-model.md) (structure with placeholder inputs, not real prices)
- Security: [docs/06-security/threat-model.md](docs/06-security/threat-model.md)
- Operations: [docs/07-operations/runbooks.md](docs/07-operations/runbooks.md)
- Testing and validation status: [docs/10-testing/test-strategy.md](docs/10-testing/test-strategy.md)

## 11. Validation status (read this)

| Check | Status |
|---|---|
| Catalogue schema and scoring logic | Unit tested |
| Vending rules | Unit tested |
| Rego tag and region policies | Unit tested |
| Terraform formatting (all modules) | Checked |
| Shared contract module | `validate` passes and evaluated |
| AWS SCP documents | Rendered, size and structure checked |
| Mermaid diagrams | Parsed without error |
| Azure and GCP module logic, provider schemas | **Not validated here**: needs provider download and credentials |
| Any apply against a real tenant | **Not done**: run in a sandbox organization first |

## 12. Trade-offs and known limitations

- Parity ratings are architect judgments; they must be reviewed against current provider capabilities before reliance.
- Built-in Azure policy GUIDs and provider constraint names should be re-verified in the live tenant.
- Control Tower, Azure Landing Zone accelerators and GCP foundation blueprints evolve; this repo does not vendor them.
- Management account, tenant root and organization admin accounts sit partly outside what SCPs and policies can restrict; see the threat model.
- Cost model uses placeholder inputs by design.

## 13. Roadmap

See [ROADMAP.md](ROADMAP.md).

## 14. Contributing, license

See [CONTRIBUTING.md](CONTRIBUTING.md), [SECURITY.md](SECURITY.md). MIT licensed.
