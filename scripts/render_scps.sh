#!/usr/bin/env bash
# Render the AWS SCP documents from the module's locals WITHOUT needing AWS
# credentials or the AWS provider, then check size limits and basic structure.
# Usage: scripts/render_scps.sh [outdir]   (requires tofu or terraform on PATH)
set -euo pipefail

TF="${TF:-$(command -v tofu || command -v terraform)}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-$ROOT/evidence/rendered-scps}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

MODULE="$ROOT/infra/modules/aws-org-baseline"
cp "$MODULE/variables.tf" "$WORK/variables.tf"

# Keep only the locals block (everything before the first resource).
awk '/^resource "aws_organizations_policy" "this"/{exit} {print}' "$MODULE/main.tf" > "$WORK/main.tf"
cat >> "$WORK/main.tf" << 'TF_EOF'
output "documents" {
  value = { for k, p in local.policies : k => p.document }
}
TF_EOF
cat > "$WORK/terraform.tfvars" << 'TF_EOF'
target_ids      = ["ou-test-00000000"]
allowed_regions = ["eu-west-1", "eu-central-1"]
TF_EOF

( cd "$WORK" && "$TF" init -backend=false -input=false >/dev/null && "$TF" apply -auto-approve -input=false >/dev/null \
  && "$TF" output -json documents > documents.json )

mkdir -p "$OUT"
python3 - "$WORK/documents.json" "$OUT" << 'PY_EOF'
import json, pathlib, sys
docs = json.load(open(sys.argv[1]))
out = pathlib.Path(sys.argv[2])
failed = False
for name, raw in docs.items():
    doc = json.loads(raw)
    size = len(raw)
    assert doc["Version"] == "2012-10-17", name
    sids = [s["Sid"] for s in doc["Statement"]]
    assert len(sids) == len(set(sids)), f"duplicate Sid in {name}"
    for s in doc["Statement"]:
        assert s["Effect"] == "Deny", f"{name}/{s['Sid']}: SCP guardrails must be Deny"
        assert ("Action" in s) ^ ("NotAction" in s), f"{name}/{s['Sid']}: need Action xor NotAction"
    (out / f"{name}.json").write_text(json.dumps(doc, indent=2) + "\n")
    status = "OK" if size <= 5120 else "TOO LARGE"
    failed |= size > 5120
    print(f"{name:8s} statements={len(sids)} size={size:5d}/5120 {status}")
sys.exit(1 if failed else 0)
PY_EOF
