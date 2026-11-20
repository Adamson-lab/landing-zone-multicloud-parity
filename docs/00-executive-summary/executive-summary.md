# Executive summary

## The problem
The organization runs workloads on AWS, Azure and Google Cloud. Each cloud has its own baseline, built at different times by different teams. The result is predictable: the same policy question (where may data live, who can turn off logging, how are costs attributed) has three different answers, and demonstrating compliance means three separate evidence efforts.

## The decision needed
Approve a **guardrail catalogue** as the single statement of platform intent, and fund a small platform team to implement it natively on each cloud and report a **parity score** monthly.

## The approach
1. Define 24 guardrails once, in plain language, mapped to recognised control frameworks.
2. Implement each with the cloud's own mechanism (service control policies, Azure Policy, Organization Policy) so enforcement does not depend on any pipeline being healthy.
3. Add pipeline checks as a second layer and as a compensating control where a cloud cannot enforce natively.
4. Roll out in stages: observe first, enforce later.
5. Provision all new accounts, subscriptions and projects from one request format.

## What leadership gets
- A single view of governance maturity across clouds, with the gaps named and ranked by severity.
- Faster, auditable provisioning with the same required metadata everywhere.
- Evidence packs that answer an auditor once, not three times.
- A documented position on vendor concentration and exit (what is portable and what is not).

## What this does not promise
- It does not make the clouds equivalent. The catalogue records where they are not.
- It does not remove the need for application-level security.
- The cost figures in this repository are a model structure with placeholder inputs. They must be replaced with negotiated rates and measured volumes before any business case relies on them.

## Honest status
The repository is a design with tested tooling (scoring, vending rules, policy checks, rendered policy documents). The infrastructure modules are format-checked but have not been applied to live tenants. A sandbox pilot is the next step and the first decision gate.

## Top risks (see risk register)
1. Over-trusting the parity score when ratings are unreviewed.
2. A badly staged deny policy blocking legitimate work.
3. Control plane concentration: identity provider outage affects all three clouds.
4. Platform team capacity: the largest cost driver in the model is people.

## Ask
Approve the sandbox pilot (audit mode only), name an accountable owner for the catalogue, and nominate reviewers from security, finance and one workload team.
