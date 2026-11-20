# Contributing

1. Branch from `main`; keep branches short-lived.
2. Use Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`).
3. Run `make test` before opening a pull request. Run `make docs` if you changed the catalogue or a diagram.
4. Open a pull request using the template. Guardrail, interface and operating-model changes need an ADR.
5. Rating changes need evidence (provider documentation or sandbox test result) and security review.
6. Never commit secrets, real account, subscription, project or tenant identifiers, or customer data. Use placeholders.

Style: HCL formatted with `tofu fmt`; Rego formatted with `opa fmt`; Python 3.10+ with type-light, readable code; documents in plain, direct language.
