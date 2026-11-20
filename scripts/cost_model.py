#!/usr/bin/env python3
"""Landing zone platform run-cost model (structure, not prices).

total/month = sum over clouds of containers * per-container baseline cost
            + log ingest and cumulative storage cost
            + fixed platform tooling
            + team cost / 12

Inputs come from a YAML file. The shipped example is ILLUSTRATIVE ONLY and the
tool says so in its output whenever `illustrative: true` is set.
"""
import argparse
import sys
from pathlib import Path

import yaml

CLOUDS = ("aws", "azure", "gcp")


def monthly_cost(inp: dict, containers: dict, log_factor: float = 1.0) -> dict:
    pc = inp["per_container_monthly"]
    up = inp["unit_prices"]
    months = inp["retention_months"]
    per_container = pc["security_tooling"] + pc["policy_and_config_eval"] + pc["budget_and_backup_baseline"]
    baseline = sum(n * per_container for n in containers.values())
    logs = 0.0
    for cloud, n in containers.items():
        gb = n * pc["audit_log_gb"] * log_factor
        ingest = gb * up["log_ingest_per_gb"][cloud]
        # steady state holds `months` months of data; average held volume is full retention
        storage = gb * months * up["log_storage_per_gb_month"][cloud]
        logs += ingest + storage
    fixed = sum(inp["fixed_monthly"].values())
    team = inp["team"]["platform_fte"] * inp["team"]["loaded_annual_cost_per_fte"] / 12
    total = baseline + logs + fixed + team
    n_total = sum(containers.values())
    return {"baseline": baseline, "logs": logs, "fixed": fixed, "team": team, "total": total,
            "per_container": total / n_total if n_total else None, "containers": n_total}


def report(inp: dict) -> str:
    lines = []
    if inp.get("illustrative"):
        lines += ["WARNING: inputs are ILLUSTRATIVE PLACEHOLDERS, not real prices.", ""]
    lines += ["| Scenario | Containers | Baseline | Logs | Fixed | Team | Total/month | Total/year | Per container/month |",
              "|---|---|---|---|---|---|---|---|---|"]
    for name, sc in inp["scenarios"].items():
        r = monthly_cost(inp, sc["containers"])
        lines.append(f"| {name} | {r['containers']} | {r['baseline']:,.0f} | {r['logs']:,.0f} | {r['fixed']:,.0f} | "
                     f"{r['team']:,.0f} | {r['total']:,.0f} | {r['total'] * 12:,.0f} | {r['per_container']:,.0f} |")
    lines += ["", "Log volume sensitivity (medium scenario, total per month):", ""]
    base = inp["scenarios"].get("medium", next(iter(inp["scenarios"].values())))["containers"]
    for f in inp["sensitivity"]["log_volume_factors"]:
        lines.append(f"- log volume x{f}: {monthly_cost(inp, base, f)['total']:,.0f}")
    return "\n".join(lines)


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("inputs", nargs="?", default=str(Path(__file__).resolve().parent.parent / "docs/08-cost-and-finance/cost-inputs.example.yaml"))
    args = ap.parse_args(argv)
    print(report(yaml.safe_load(Path(args.inputs).read_text(encoding="utf-8"))))
    return 0


if __name__ == "__main__":
    sys.exit(main())
