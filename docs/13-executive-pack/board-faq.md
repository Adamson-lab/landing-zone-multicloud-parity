# Executive FAQ

**1. Are the three clouds equivalent after this?** No. The catalogue records where they are not and what that costs.

**2. Why not a single abstraction layer?** It would hide differences, reduce controls to the common denominator, and add a product to operate (ADR 0001).

**3. What happens if the pipeline fails?** Existing guardrails keep enforcing because they are native to each cloud (ADR 0002). Vending and changes pause.

**4. What is the biggest security risk?** The platform's own credentials and the identity provider, because they reach everything (threat model T-04, T-11).

**5. How do we know the parity score is honest?** Ratings are reviewed by security through pull requests and re-rated quarterly. The score is a communication aid, and the repo says so.

**6. What does it cost?** The model structure is provided with placeholder inputs. Real cost needs negotiated rates and measured log volumes. People cost is the main driver.

**7. What is actually built today?** Tested tooling and policy checks, plus baseline modules that cover 8 of 24 guardrails for AWS, 6 of 22 for Azure and 9 of 23 for GCP in code. Modules are not yet applied to live tenants.

**8. Can a deny policy break production?** Yes if mishandled. Hence staged rollout, sandbox first, and a rollback runbook. AWS has no dry-run for service control policies, so the staging is procedural.

**9. How does this help audits?** Control intent, mechanism, ownership and change history sit in one repository with a mapping to recognised control frameworks.

**10. What about data residency?** Region controls exist natively on each cloud. Global services and some resource types fall outside them, so regulated data needs reviewed services. Legal confirms adequacy.

**11. How locked in are we?** Intents, tagging, request format and log schema are portable. Native mechanisms are not. The exit analysis lists which is which.

**12. Who owns this?** Platform team operates; CCoE lead owns the catalogue; the Architecture Review Board decides platform-wide changes; the CISO accepts residual risk.

**13. What do we need from the business?** A named owner, reviewers from security, finance and one workload team, and willingness to measure baselines.

**14. When do we know to stop?** See stop criteria in the executive brief.

**15. What is the first step?** A sandbox pilot in audit mode across all three clouds.
