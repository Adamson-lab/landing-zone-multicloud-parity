import copy
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import vend  # noqa: E402

PROD = yaml.safe_load((ROOT / "vending/examples/payments-api.yaml").read_text())
SANDBOX = yaml.safe_load((ROOT / "vending/examples/analytics-sandbox.yaml").read_text())


def mod(base, **kw):
    r = copy.deepcopy(base)
    for k, v in kw.items():
        if v is None:
            r.pop(k, None)
        else:
            r[k] = v
    return r


def test_examples_are_valid():
    assert vend.validate(PROD) == []
    assert vend.validate(SANDBOX) == []


def test_sandbox_needs_ttl():
    assert any("R1" in e for e in vend.validate(mod(SANDBOX, sandbox_ttl_days=None)))


def test_sandbox_budget_cap():
    assert any("R1" in e for e in vend.validate(mod(SANDBOX, monthly_budget_usd=5000)))


def test_sandbox_rejects_regulated_data():
    assert any("R1" in e for e in vend.validate(mod(SANDBOX, data_classification="restricted")))


def test_ttl_forbidden_outside_sandbox():
    assert any("R2" in e for e in vend.validate(mod(PROD, sandbox_ttl_days=7)))


def test_prod_requires_budget():
    assert any("R3" in e for e in vend.validate(mod(PROD, monthly_budget_usd=None)))


def test_restricted_with_ingress_blocked():
    assert any("R4" in e for e in vend.validate(mod(PROD, internet_ingress=True)))


def test_azure_needs_landing_zone():
    assert any("R5" in e for e in vend.validate(mod(PROD, azure_landing_zone=None)))


def test_schema_rejects_unknown_field_and_bad_pattern():
    assert vend.validate(mod(PROD, surprise=1))
    assert vend.validate(mod(PROD, workload_name="Bad Name"))


def test_resolve_prod_two_clouds():
    out = vend.resolve(PROD)
    assert out["placements"]["aws"] == {"container": "account", "name": "payments-api-prod", "parent": "Workloads/Prod"}
    assert out["placements"]["azure"]["management_group"] == "Landing Zones/Corp"
    assert out["tags"]["data-classification"] == "restricted"
    assert set(out["tags"]) == {"owner", "cost-center", "environment", "data-classification"}


def test_resolve_gcp_sandbox():
    out = vend.resolve(SANDBOX)
    assert out["placements"]["gcp"] == {"container": "project", "name": "analytics-spike-sandbox", "parent": "sandbox"}


def test_all_tag_values_are_valid_gcp_labels():
    for req in (PROD, SANDBOX):
        for k, v in vend.resolve(req)["tags"].items():
            assert vend.GCP_LABEL_VALUE.match(v), f"tag {k}={v!r} is not a valid GCP label value"
            assert vend.GCP_LABEL_VALUE.match(k)


def test_owner_alias_strips_domain_and_illegal_characters():
    assert vend.owner_alias("Jane.Doe+ops@Example.com") == "jane-doe-ops"
    assert vend.label_safe("A B/C") == "a-b-c"
    assert len(vend.label_safe("x" * 100)) == 63
