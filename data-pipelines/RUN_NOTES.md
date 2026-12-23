# Run notes: de_pipeline (session 25, wave d6)

Run 221044510330591, 2026-12-23. Target dev, pipeline `[dev ethan_lee] loss_ratio_marine_cargo_pipeline` (id `7a224609-2a92-4f26-9501-038b9ccfdb59`), serverless, triggered.

## Final update

* Update `603c2cdf-3d18-4f73-a80c-bf389742d660`: `COMPLETED` (started 03:09:43 UTC, ended 03:10:50 UTC). No error or warning events.
* No pipeline budget is set (`runtime_targets.de_pipeline.stability` has no `max_failed_records` / `max_dropped_records`), so nothing is enforced; the counts below are compared with the design.

## Rows per table

| table | schema | rows |
|---|---|---|
| t_claim | dev_ethan_lee_transform_v2 | 223 |
| t_claim_financials | dev_ethan_lee_transform_v2 | 447 |
| t_claim_interest | dev_ethan_lee_transform_v2 | 670 |
| t_policy | dev_ethan_lee_transform_v2 | 219 |
| t_fx_rate | dev_ethan_lee_transform_v2 | 30,312 |
| t_client | dev_ethan_lee_transform_v2 | 48 |
| t_*_quarantine (6 tables) | dev_ethan_lee_transform_v2 | 0 each |
| claim_loss | dev_ethan_lee_published_v2 | 670 |
| policy_loss_ratio | dev_ethan_lee_published_v2 | 219 |
| claim_loss_by_client_year_currency | dev_ethan_lee_published_v2 | 220 |
| dim_client | dev_ethan_lee_published_v2 | 48 |
| dim_policy | dev_ethan_lee_published_v2 | 219 |

Spot checks: `claim_loss_by_client_year_currency` has 220 keys and incurred 24,668,994 (the control total in the design); `claim_loss` incurred gross is also 24,668,994; no row of `claim_loss` or `policy_loss_ratio` lacks an FX rate. Incurred USD / gross premium by underwriting year: 2021 0.4634, 2022 0.0350, 2023 0.0470, 2024 0.0653, 2025 0.0378, 2026 0 (no claims), the same as the design's test.

## Expectations (failed records; design count)

| dataset | expectation | action | passed | failed | design |
|---|---|---|---|---|---|
| t_claim | claim_key_unique | fail | 223 | 0 | 0 |
| t_claim | claim_has_policy | drop | 223 | 0 | 0 |
| t_claim | claim_has_client | drop | 223 | 0 | 0 |
| t_claim | accident_in_policy_period | warn | 223 | 0 | 0 |
| t_claim_financials | incurred_equals_paid_plus_outstanding | warn | 447 | 0 | 0 |
| t_claim_financials | amounts_not_negative | warn | 447 | 0 | 0 |
| t_claim_financials | known_currency | drop | 447 | 0 | 0 |
| t_claim_financials | claim_exists | drop | 447 | 0 | 0 |
| t_claim_financials | is_current | drop | 447 | 0 | 0 |
| t_claim_interest | known_interest | drop | 670 | 0 | 0 |
| t_claim_interest | claim_exists | drop | 670 | 0 | 0 |
| t_claim_interest | amounts_not_negative | warn | 670 | 0 | 0 |
| t_claim_interest_ties_check | ties_to_financials | warn | 224 | 0 | 0 pairs |
| t_policy | premium_positive | drop | 219 | 0 | 0 |
| t_policy | inception_present | drop | 219 | 0 | 0 |
| t_policy | premium_currency_usd | warn | 219 | 0 | 0 |
| t_policy | policy_has_client | warn | 219 | 0 | 0 |
| t_fx_rate | rate_positive | drop | 30,312 | 0 | 0 |
| t_fx_rate_fresh_check | rate_fresh | warn | 3 | 0 | 0 |
| t_client | party_key_unique | fail | 48 | 0 | 0 |

Dropped records: 0 on every flow. Every count equals the design; no expectation was changed. Nothing to note for Gate 2 from the expectations.

## Attempts

1. Update `01b0d12f-04f0-402c-afab-14d9cc2bb48b`: FAILED at analysis, `TABLE_OR_VIEW_NOT_FOUND` for `t_claim` / `t_claim_interest`. A pipeline dataset read through `IDENTIFIER(:...)` inside a CTE is looked up in the catalog instead of the pipeline graph (top-level `FROM` / `JOIN` reads resolve). Fix: each such read moved into a top-level temporary view (`t_policy_claim_client`, `t_claim_interest_ties_interest`, `t_claim_interest_ties_financials`, `claim_loss_recoveries`, `claim_loss_interest`, `claim_loss_base`, `policy_loss_ratio_claims`); the logic is unchanged. Files: `transformations/transform/t_policy.sql`, `transformations/transform/t_claim_interest.sql`, `transformations/published/claim_loss.sql`, `transformations/published/policy_loss_ratio.sql`.
2. Update `603c2cdf-3d18-4f73-a80c-bf389742d660`: COMPLETED, stable.

Convention for later edits: read pipeline datasets via `IDENTIFIER()` only in a top-level `FROM`/`JOIN`, never in a CTE.
