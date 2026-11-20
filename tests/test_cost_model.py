import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import cost_model as cm  # noqa: E402

INP = {
    "per_container_monthly": {"audit_log_gb": 10, "security_tooling": 20, "policy_and_config_eval": 5, "budget_and_backup_baseline": 5},
    "unit_prices": {"log_ingest_per_gb": {"aws": 1.0, "azure": 1.0, "gcp": 1.0},
                    "log_storage_per_gb_month": {"aws": 0.1, "azure": 0.1, "gcp": 0.1}},
    "retention_months": 10,
    "fixed_monthly": {"a": 100, "b": 200},
    "team": {"platform_fte": 2, "loaded_annual_cost_per_fte": 12000},
}


def test_hand_computed_total():
    r = cm.monthly_cost(INP, {"aws": 2, "azure": 0, "gcp": 0})
    assert r["baseline"] == 2 * 30
    # gb = 2*10 = 20 ; ingest 20*1 ; storage 20*10*0.1 = 20
    assert r["logs"] == 40
    assert r["fixed"] == 300
    assert r["team"] == 2000
    assert r["total"] == 60 + 40 + 300 + 2000


def test_log_factor_scales_only_logs():
    a = cm.monthly_cost(INP, {"aws": 1}, 1.0)
    b = cm.monthly_cost(INP, {"aws": 1}, 2.0)
    assert b["logs"] == 2 * a["logs"] and b["baseline"] == a["baseline"]


def test_per_container_cost_falls_with_scale():
    small = cm.monthly_cost(INP, {"aws": 5})["per_container"]
    large = cm.monthly_cost(INP, {"aws": 500})["per_container"]
    assert large < small


def test_example_inputs_flag_illustrative():
    inp = yaml.safe_load((ROOT / "docs/08-cost-and-finance/cost-inputs.example.yaml").read_text())
    assert inp["illustrative"] is True
    assert "ILLUSTRATIVE" in cm.report(inp)
