# Gate 2 (data), round 1: loss_ratio_marine_cargo

Session 26 (wave d7), build run 221044510330591, 2026-12-23. Answer the questions in [questions.yaml](questions.yaml), fill in `sign_off`, commit and push, then run `wtw-agentic-de continue`.

These may be development data: every number here is a build check, not a client result. Full detail and SQL: [docs/reconciliation/results.md](../../../docs/reconciliation/results.md).

## What was built

Pipeline `de_pipeline` (update `603c2cdf-3d18-4f73-a80c-bf389742d660`, COMPLETED, session 25) wrote the transform tables in `crb_we_marine_uat.dev_ethan_lee_transform_v2` and the published tables `claim_loss` (670 rows), `policy_loss_ratio` (219), `claim_loss_by_client_year_currency` (220), `dim_client` (48) and `dim_policy` (219) in `crb_we_marine_uat.dev_ethan_lee_published_v2`, following the Gate 1 design as signed off.

## Control reconciliation

Control `client_incurred_claims` (authoritative; 43 PDF client statements, 220 rows; tolerance relative 0.001, absolute 1.0; native currency) against `claim_loss_by_client_year_currency`:

| Keys | Matched | Mismatched (incurred / paid / outstanding) | Only in control | Only in published |
| --- | --- | --- | --- | --- |
| 220 | 220 | 0 / 0 / 0 | 0 | 0 |

| Currency | Incurred (control = published) | Paid | Outstanding |
| --- | --- | --- | --- |
| EUR | 1,225,526 | 1,225,526 | 0 |
| GBP | 1,683,995 | 1,663,995 | 20,000 |
| USD | 21,759,473 | 21,709,473 | 50,000 |

Every key is exact (largest difference 0.00). An independent path, `claim_loss` (built from the claim interest layer) summed to the control grain, also matches 220/220. There are no mismatch groups, so no mismatch finding is raised; the one question asks you to accept the reconciliation. Causes checked and ruled out: [mismatches/client_incurred_claims.md](../../../docs/reconciliation/mismatches/client_incurred_claims.md).

as_of: the control declares 2026-12-20 and the claim financials are valued at 2026-12-20. The statements carry no valuation date of their own (noted at Gate 1), so this is taken from the control's declaration.

## Expectations

Every expectation failed 0 rows and dropped 0 rows, and all six quarantine tables are empty, equal to the design's count of 0 (data-pipelines/RUN_NOTES.md). No rejection is above the design's expectation, so no expectation finding is raised.

## Known gaps carried from Gate 1

* Conveyance is `unknown` on every row (answer `proceed_without` to `conveyance_source`).
* The loss ratio denominator is written gross premium (`earned_premium_source` = `not_available`).

These were decided at Gate 1 and are not asked again.
