#!/usr/bin/env python3
"""Validate a workload request and resolve it to per-cloud container placements.

Business rules beyond the JSON schema live here so they are testable:
  R1 sandbox requests require sandbox_ttl_days and a budget <= SANDBOX_MAX_BUDGET
  R2 non-sandbox requests must not set sandbox_ttl_days
  R3 prod and restricted data require monthly_budget_usd (FinOps accountability)
  R4 restricted data with internet_ingress=true needs a documented exception
  R5 Azure placement needs azure_landing_zone for non-sandbox requests
"""
import json
import re
import sys
from pathlib import Path

import yaml
from jsonschema import Draft202012Validator

ROOT = Path(__file__).resolve().parent.parent
SCHEMA = ROOT / "vending/request.schema.json"
SANDBOX_MAX_BUDGET = 500

# environment -> placement per cloud. AWS values are flat, Control Tower registered OU names
# (Account Factory expects registered OU names, not nested paths).
PLACEMENT = {
    "aws": {"prod": "Workloads-Prod", "nonprod": "Workloads-NonProd", "dev": "Workloads-NonProd", "sandbox": "Sandbox"},
    "gcp": {"prod": "workloads-prod", "nonprod": "workloads-nonprod", "dev": "workloads-nonprod", "sandbox": "sandbox"},
}


def validate(req: dict) -> list:
    schema = json.loads(SCHEMA.read_text(encoding="utf-8"))
    errors = [f"{'/'.join(map(str, e.absolute_path)) or '<root>'}: {e.message}"
              for e in Draft202012Validator(schema).iter_errors(req)]
    if errors:
        return errors
    env, cls = req["environment"], req["data_classification"]
    budget = req.get("monthly_budget_usd")
    if env == "sandbox":
        if "sandbox_ttl_days" not in req:
            errors.append("R1: sandbox requests require sandbox_ttl_days")
        if budget is None or budget > SANDBOX_MAX_BUDGET:
            errors.append(f"R1: sandbox budget must be set and <= {SANDBOX_MAX_BUDGET}")
        if cls in ("confidential", "restricted"):
            errors.append("R1: confidential/restricted data is not allowed in sandbox")
    elif "sandbox_ttl_days" in req:
        errors.append("R2: sandbox_ttl_days is only valid for sandbox requests")
    if (env == "prod" or cls == "restricted") and budget is None:
        errors.append("R3: prod or restricted workloads require monthly_budget_usd")
    if cls == "restricted" and req.get("internet_ingress"):
        errors.append("R4: restricted data with internet ingress requires an approved exception")
    if "azure" in req["clouds"] and env != "sandbox" and "azure_landing_zone" not in req:
        errors.append("R5: azure placement needs azure_landing_zone (corp|online)")
    return errors


GCP_LABEL_VALUE = re.compile(r"^[a-z0-9_-]{0,63}$")


def label_safe(value: str) -> str:
    """Make a value valid for every cloud (GCP label rules are the strictest)."""
    out = re.sub(r"[^a-z0-9_-]", "-", value.lower())
    return out[:63]


def owner_alias(email: str) -> str:
    """Owner tag value: the email local part, made label-safe. The full email stays in the request record."""
    return label_safe(email.split("@", 1)[0])


def resolve(req: dict) -> dict:
    """Return the container each cloud should create, plus mandatory tags."""
    tags = {"owner": owner_alias(req["owner_email"]), "cost-center": req["cost_center"],
            "environment": req["environment"], "data-classification": req["data_classification"]}
    out = {"request_id": req["request_id"], "tags": tags, "placements": {}}
    env = req["environment"]
    name = f"{req['workload_name']}-{env}"
    for cloud in req["clouds"]:
        if cloud == "azure":
            mg = "Sandbox" if env == "sandbox" else f"Landing Zones/{req['azure_landing_zone'].title()}"
            out["placements"]["azure"] = {"container": "subscription", "name": name, "management_group": mg}
        else:
            kind = "account" if cloud == "aws" else "project"
            out["placements"][cloud] = {"container": kind, "name": name, "parent": PLACEMENT[cloud][env]}
    return out


def main(argv=None) -> int:
    paths = [Path(p) for p in (argv if argv is not None else sys.argv[1:])]
    if not paths:
        print("usage: vend.py request.yaml [...]", file=sys.stderr)
        return 2
    rc = 0
    for path in paths:
        req = yaml.safe_load(path.read_text(encoding="utf-8"))
        errors = validate(req)
        if errors:
            rc = 1
            print(f"FAIL {path}", *[f"  - {e}" for e in errors], sep="\n", file=sys.stderr)
        else:
            print(json.dumps(resolve(req), indent=2))
    return rc


if __name__ == "__main__":
    sys.exit(main())
