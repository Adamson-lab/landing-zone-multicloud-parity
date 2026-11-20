import copy
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import parity_score as ps  # noqa: E402

CAT = ps.load(ROOT / "catalogues/guardrail-catalogue.yaml")
SCHEMA = ROOT / "catalogues/guardrail-catalogue.schema.json"


def _g(aws, azure, gcp, severity="high"):
    c = lambda p: {"parity": p, "mechanism": "mechanism text", "impl": "documented"}
    return {"id": "GR-999", "name": "test guardrail", "intent": "test intent text", "type": "preventive",
            "severity": severity, "controls": ["X"], "aws": c(aws), "azure": c(azure), "gcp": c(gcp)}


def test_real_catalogue_is_valid():
    assert ps.validate(CAT, SCHEMA) == []


def test_ids_unique_and_sequential():
    ids = [g["id"] for g in CAT["guardrails"]]
    assert ids == sorted(ids) and len(ids) == len(set(ids))


def test_every_guardrail_maps_to_a_control():
    assert all(g["controls"] for g in CAT["guardrails"])


def test_scoring_math():
    cat = {"guardrails": [_g("full", "partial", "custom"), _g("na", "full", "full")]}
    r = ps.score(cat)
    assert r["aws"]["score"] == 100.0      # only the first counts (second is n/a)
    assert r["azure"]["score"] == 75.0     # (0.5 + 1) / 2
    assert r["gcp"]["score"] == 62.5       # (0.25 + 1) / 2


def test_weighting_changes_result():
    cat = {"guardrails": [_g("full", "full", "full", "low"), _g("custom", "custom", "custom", "critical")]}
    assert ps.score(cat)["aws"]["score"] == 62.5
    assert ps.score(cat, weighted=True)["aws"]["score"] == 40.0   # (1*1 + 4*0.25) / 5


def test_gaps_ignore_na_and_agreement():
    cat = {"guardrails": [_g("full", "full", "na"), _g("full", "partial", "full")]}
    assert [g["id"] for g in ps.gaps(cat)] == ["GR-999"] and len(ps.gaps(cat)) == 1


def test_validation_rejects_bad_rating_and_duplicates():
    bad = copy.deepcopy(CAT)
    bad["guardrails"][0]["aws"]["parity"] = "great"
    assert ps.validate(bad, SCHEMA)
    dup = copy.deepcopy(CAT)
    dup["guardrails"].append(copy.deepcopy(dup["guardrails"][0]))
    assert any("duplicate" in e for e in ps.validate(dup, SCHEMA))


def test_coverage_counts_only_applicable_cells():
    cat = {"guardrails": [_g("full", "na", "full"), _g("full", "full", "full")]}
    cat["guardrails"][0]["aws"]["impl"] = "module"
    cov = ps.coverage(cat)
    assert cov["aws"] == {"module": 1, "managed": 0, "documented": 1, "applicable": 2}
    assert cov["azure"]["applicable"] == 1


def test_impl_field_required_and_constrained():
    bad = copy.deepcopy(CAT)
    bad["guardrails"][0]["aws"]["impl"] = "magic"
    assert ps.validate(bad, SCHEMA)
    missing = copy.deepcopy(CAT)
    del missing["guardrails"][0]["gcp"]["impl"]
    assert ps.validate(missing, SCHEMA)


def test_module_claims_match_real_code():
    """Every guardrail claimed as module-implemented must be referenced in that cloud's module source."""
    mod_dirs = {"aws": "aws-org-baseline", "azure": "azure-mg-baseline", "gcp": "gcp-org-baseline"}
    for cloud, d in mod_dirs.items():
        src = "".join(p.read_text() for p in (ROOT / "infra/modules" / d).glob("*.tf"))
        for g in CAT["guardrails"]:
            if g[cloud]["impl"] == "module":
                assert g["id"] in src, f"{g['id']} claimed implemented for {cloud} but not referenced in module code"
