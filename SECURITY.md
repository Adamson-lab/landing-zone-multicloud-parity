# Security policy

## Reporting
Report suspected vulnerabilities or accidental disclosures privately to the maintainers (replace with your security contact). Do not open a public issue for security matters.

## Repository hygiene
- No credentials, keys, real tenant or account identifiers.
- Cloud access from CI uses federated short-lived credentials only.
- Pin GitHub Actions to full commit SHAs and review dependency updates before merge.
- Enable branch protection, required reviews, secret scanning and code scanning.

## Scope
This repository contains reference infrastructure code and governance material. Applying it to real environments is the adopter's responsibility; test in a sandbox organization first.
