# Evidence

Outputs captured from the authoring environment on 2026-11-20 (OpenTofu 1.8.5, OPA 0.68.0, Python 3.12). Regenerate with `make test` and the commands in the README.

| File | What it shows |
|---|---|
| `make-test.log` | Full `make test` run: 27 Python tests, 16 Rego tests, format check, SCP rendering, docs sync |
| `render-scps.log`, `rendered-scps/` | The three rendered SCP documents and their sizes against the 5,120 limit |
| `negative-demo.txt` | Rego policies flagging a deliberately non-compliant plan (7 findings across AWS, Azure, GCP) |
| `sample-plan-noncompliant.json` | The synthetic plan used for the negative demo |
| `vend-payments-api.json` | A valid request resolved to per-cloud placements and tags |
| `vend-rejected-request.txt` | Business rules R3, R4, R5 rejecting a risky request |
| `parity-score.md` | Severity-weighted parity score and cross-cloud disagreements |
| `cost-model-output.txt` | Cost model output, labelled ILLUSTRATIVE (placeholder inputs) |

Not evidenced here: provider-schema validation of the Azure and GCP modules and any live-tenant behaviour. See `docs/10-testing/test-strategy.md`.
