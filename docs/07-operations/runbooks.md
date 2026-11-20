# Operational runbooks

Conventions: every change goes through a pull request. Commands are illustrative of the native tooling; confirm flags in your CLI version. Never paste credentials into tickets or chat.

## RB-01 Vend a governed container
**Trigger:** approved workload request.
1. Requester adds a request file under `vending/requests/` following `vending/request.schema.json`.
2. CI runs `scripts/vend.py` (schema and business rules R1 to R5) and OPA checks.
3. Approver reviews placements and tags; merge.
4. Apply pipeline creates the account, subscription or project and applies the baseline.
5. Verify: container exists in the expected OU, management group or folder; tags present; budget set; logging flowing.
**Rollback:** move the container to the Decommissioned/Suspended location; do not delete until retention requirements are met.

## RB-02 Staged guardrail rollout (all clouds)
**Trigger:** new or changed deny guardrail.
1. Open an ADR or catalogue change; ARB decision if platform-wide.
2. Azure: deploy with `enforce=false`; review the compliance state for at least one full business cycle.
3. GCP: use organization policy dry-run (roadmap in module) or apply at the `sandbox` folder first.
4. AWS (no dry-run): attach the SCP to the Sandbox OU only; query CloudTrail for the denied action patterns; fix exemptions; then promote OU by OU (NonProd, then Prod).
5. Announce the date and the exception route.
6. Enforce; monitor denies for 7 days.
**Rollback:**
- AWS: `aws organizations detach-policy --policy-id <id> --target-id <ou-id>`
- Azure: set `enforce=false` and apply, or remove the assignment.
- GCP: `gcloud org-policies delete <constraint> --organization=<org-id>`

## RB-03 Break-glass identity access
**Trigger:** enterprise IdP unavailable or locked out.
1. Retrieve the sealed break-glass credentials per the custody procedure (two-person rule).
2. Sign in to the affected cloud with the break-glass account.
3. Perform only the minimum action; record ticket, reason and time.
4. Alerts fire on every break-glass sign-in (verify the alert is working at each quarterly test).
5. Rotate the credentials after use and reseal.
**Test cadence:** quarterly per cloud; record the result in the evidence folder (sanitised).

## RB-04 Drift response
**Trigger:** nightly plan shows changes, or native drift detection fires.
1. Triage: expected change (approved out-of-band) or unexpected.
2. Unexpected: identify actor from cloud audit logs; open a security ticket if the actor is not platform automation.
3. Restore by applying the baseline, or codify the change by pull request if it is legitimate.
4. Record cause and fix; if frequent, tighten the preventive control.
**Target:** triage within one business day for critical guardrails.

## RB-05 Policy exception
**Trigger:** workload cannot meet a guardrail.
1. Request records: guardrail ID, workload, reason, compensating control, owner, expiry (maximum 90 days, renewable once with review).
2. Single-workload scope: CCoE lead decides. Platform-wide or risk above medium: ARB and CISO.
3. Implement the narrowest scope (resource, project, account) never the whole OU.
4. Register in the exception register; monthly review; auto-reminder 14 days before expiry.
**Close:** remove the exemption on expiry unless renewed.

## RB-06 Bad policy rollout (mass deny incident)
**Trigger:** spike in access-denied errors after a policy change.
1. Declare an incident; freeze other platform changes.
2. Identify the last policy change via pull request history and cloud audit logs.
3. Roll back using the commands in RB-02.
4. Confirm recovery with the affected teams.
5. Post-incident review: why staged rollout did not catch it; update the checklist.

## RB-07 Audit log destination failure
**Trigger:** alert on missing log delivery.
1. Confirm which cloud and destination; check destination permissions and quota.
2. Restore delivery; native services buffer for a limited time (verify retention of buffering per service).
3. Run a gap analysis for the outage window and record it as an evidence gap.
4. Add a monitor if the failure was not detected within 15 minutes.

## RB-08 Terraform state recovery
**Trigger:** state corruption or loss.
1. Restore the latest versioned backup of the remote state.
2. Run a plan; expect no or minimal changes.
3. If state is lost, import resources module by module, starting with hierarchy.
4. Validate with the drift check.

## RB-09 Onboard a new region
1. Confirm legal and residency approval.
2. Update the shared contract region catalogue and the Rego standards data (they must match).
3. Pull request; checks pass; staged rollout (RB-02).
4. Update the catalogue notes if region support differs by cloud.

## RB-10 Quarterly platform assurance
1. Re-review every `partial` and `custom` rating against current provider capabilities.
2. Re-run break-glass tests (RB-03).
3. Review exception register and parity score trend.
4. Publish a one-page scorecard to the governance board.
