#!/usr/bin/env python3
"""Compute a transparent parity score per cloud from the guardrail catalogue.

Scoring: full=1.0, partial=0.5, custom=0.25, na excluded from the denominator.
Severity weighting is optional (--weighted): low=1, medium=2, high=3, critical=4.
The score is a communication aid for governance, not a security rating.
"""
import argparse
import json
import sys
from pathlib import Path

import yaml
from jsonschema import Draft202012Validator

ROOT = Path(__file__).resolve().parent.parent
POINTS = {"full": 1.0, "partial": 0.5, "custom": 0.25}
WEIGHT = {"low": 1, "medium": 2, "high": 3, "critical": 4}
CLOUDS = ("aws", "azure", "gcp")


def load(path: Path) -> dict:
    return yaml.safe_load(path.read_text(encoding="utf-8"))


def validate(catalogue: dict, schema_path: Path) -> list:
    schema = json.loads(schema_path.read_text(encoding="utf-8"))
    errors = [f"{'/'.join(map(str, e.absolute_path))}: {e.message}"
              for e in Draft202012Validator(schema).iter_errors(catalogue)]
    ids = [g["id"] for g in catalogue.get("guardrails", [])]
    dupes = sorted({i for i in ids if ids.count(i) > 1})
    if dupes:
        errors.append(f"duplicate guardrail ids: {dupes}")
    return errors


def score(catalogue: dict, weighted: bool = False) -> dict:
    result = {}
    for cloud in CLOUDS:
        earned = possible = 0.0
        counts = {"full": 0, "partial": 0, "custom": 0, "na": 0}
        for g in catalogue["guardrails"]:
            rating = g[cloud]["parity"]
            counts[rating] += 1
            if rating == "na":
                continue
            w = WEIGHT[g["severity"]] if weighted else 1
            possible += w
            earned += w * POINTS[rating]
        result[cloud] = {"score": round(100 * earned / possible, 1) if possible else None, **counts}
    return result


def coverage(catalogue: dict) -> dict:
    """What this repository actually delivers per cloud (applicable guardrails only)."""
    out = {}
    for cloud in CLOUDS:
        counts = {"module": 0, "managed": 0, "documented": 0}
        for g in catalogue["guardrails"]:
            if g[cloud]["parity"] != "na":
                counts[g[cloud]["impl"]] += 1
        counts["applicable"] = sum(counts.values())
        out[cloud] = counts
    return out


def gaps(catalogue: dict) -> list:
    """Guardrails where clouds disagree, i.e. where parity work is needed."""
    out = []
    for g in catalogue["guardrails"]:
        ratings = {c: g[c]["parity"] for c in CLOUDS}
        applicable = {r for r in ratings.values() if r != "na"}
        if len(applicable) > 1:
            out.append({"id": g["id"], "name": g["name"], "severity": g["severity"], "ratings": ratings})
    return out


def to_markdown(res: dict, weighted: bool, gap_rows: list) -> str:
    lines = [f"Parity score ({'severity-weighted' if weighted else 'unweighted'})", "",
             "| Cloud | Score | Full | Partial | Custom | N/A |", "|---|---|---|---|---|---|"]
    for cloud in CLOUDS:
        r = res[cloud]
        lines.append(f"| {cloud.upper()} | {r['score']} | {r['full']} | {r['partial']} | {r['custom']} | {r['na']} |")
    lines += ["", f"Guardrails with cross-cloud disagreement: {len(gap_rows)}", "",
              "| ID | Guardrail | Severity | AWS | Azure | GCP |", "|---|---|---|---|---|---|"]
    for g in sorted(gap_rows, key=lambda x: (-WEIGHT[x["severity"]], x["id"])):
        r = g["ratings"]
        lines.append(f"| {g['id']} | {g['name']} | {g['severity']} | {r['aws']} | {r['azure']} | {r['gcp']} |")
    return "\n".join(lines)


def main(argv=None) -> int:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--catalogue", default=str(ROOT / "catalogues/guardrail-catalogue.yaml"))
    p.add_argument("--schema", default=str(ROOT / "catalogues/guardrail-catalogue.schema.json"))
    p.add_argument("--weighted", action="store_true")
    p.add_argument("--json", action="store_true", help="emit JSON instead of Markdown")
    args = p.parse_args(argv)

    cat = load(Path(args.catalogue))
    errors = validate(cat, Path(args.schema))
    if errors:
        print("Catalogue validation failed:", *errors, sep="\n  ", file=sys.stderr)
        return 1
    res, gap_rows = score(cat, args.weighted), gaps(cat)
    print(json.dumps({"scores": res, "gaps": gap_rows}, indent=2) if args.json
          else to_markdown(res, args.weighted, gap_rows))
    return 0


if __name__ == "__main__":
    sys.exit(main())
