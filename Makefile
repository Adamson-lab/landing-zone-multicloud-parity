# Landing zone parity blueprint: local developer tasks.
# Tools: python3, pytest, opa, tofu or terraform, node (for diagram checks).
TF ?= $(shell command -v tofu || command -v terraform)

.PHONY: test py-test rego-test fmt-check render-scps docs docs-check diagrams-check score cost clean help

help:
	@grep -E '^[a-z-]+:' Makefile | cut -d: -f1 | sort

test: py-test rego-test fmt-check render-scps docs-check ## everything that needs no cloud credentials

py-test:
	python3 -m pytest tests -q

rego-test:
	opa check policies
	opa test policies/rego policies/data

fmt-check:
	$(TF) fmt -check -recursive infra

render-scps:
	TF=$(TF) scripts/render_scps.sh

docs:
	python3 scripts/build_docs.py

docs-check:
	python3 scripts/build_docs.py --check

diagrams-check:
	npm install --no-audit --no-fund
	node scripts/check_mermaid.mjs .

score:
	python3 scripts/parity_score.py --weighted

cost:
	python3 scripts/cost_model.py

clean:
	rm -rf .pytest_cache .terraform node_modules evidence/rendered-scps
