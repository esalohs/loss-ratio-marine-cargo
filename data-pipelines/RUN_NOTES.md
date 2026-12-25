# Run notes: de_pipeline (development)

Session 25 (wave d6), build run 162490894450534, 2026-12-25.

* Pipeline: `[dev ethan_lee] loss_ratio_marine_cargo_pipeline` (`c9accbcb-a566-4fe4-918c-c98d98c2b3b5`), bundle target `dev`.
* Final update: `918c1a8e-1742-44de-9236-d88d39e36a70`, `COMPLETED` (2026-12-25 16:50:38 to 16:51:36 UTC). No ERROR or WARN events in the update's event log.
* Budget: `runtime_targets.de_pipeline.stability` sets no `max_failed_records` / `max_dropped_records`, so none is enforced. Every expectation matches the design count (0).

## Rows per table (written by the final update)

| table | schema | rows | note |
|---|---|---|---|
| t_fx_rate | transform | 3 | |
| t_policy | transform | 219 | |
| t_policy_quarantine | transform | 0 | quarantine |
| t_claim | transform | 223 | |
| t_claim_quarantine | transform | 0 | quarantine |
| t_claim_financial | transform | 447 | |
| t_claim_financial_quarantine | transform | 0 | quarantine |
| policy_loss_ratio | published | 219 | |
| loss_ratio_by_year_class | published | 13 | |
| claim_financials | published | 447 | |
| excluded_records | published | 0 | designed as 0 rows today (fed only by quarantines and flagged warn rows, all 0) |

`t_fx_rate_check` is a private dataset (count check for `fx_one_rate_per_currency`, 3 rows) and is not published to Unity Catalog.

`loss_ratio_by_year_class` equals the design's expected results table on every year and the portfolio row (portfolio: 219 policies, earned 135,969,863, incurred 25,233,970, 223 claims, loss ratio 0.1856; `is_immature` true for 2025 and 2026).

## Expectations (failed records, final update)

| expectation | dataset | action | passed | failed | designed |
|---|---|---|---|---|---|
| fx_rate_positive | t_fx_rate | fail | 3 | 0 | 0 |
| fx_one_rate_per_currency | t_fx_rate_check | fail | 3 | 0 | 0 |
| policy_id_present | t_policy_checked | fail | 219 | 0 | 0 |
| policy_period_valid | t_policy_checked | drop | 219 | 0 | 0 |
| policy_currency_present | t_policy_checked | drop | 219 | 0 | 0 |
| policy_fx_rate_found | t_policy_checked | drop | 219 | 0 | 0 |
| policy_claim_link_present | t_policy_checked | warn | 219 | 0 | 0 |
| earned_premium_positive | t_policy_checked | warn | 219 | 0 | 0 |
| valuation_date_present | t_policy_checked | fail | 219 | 0 | 0 |
| claim_policy_matched | t_claim_checked | drop | 223 | 0 | 0 |
| claim_consistent | t_claim_checked | drop | 223 | 0 | 0 |
| claim_loss_date_in_period | t_claim_checked | warn | 223 | 0 | 0 |
| claim_client_not_broker_office | t_claim_checked | warn | 223 | 0 | 0 |
| claim_client_found | t_claim_checked | warn | 223 | 0 | 0 |
| financial_claim_matched | t_claim_financial_checked | drop | 447 | 0 | 0 |
| financial_is_current | t_claim_financial_checked | drop | 447 | 0 | 0 |
| financial_consistent | t_claim_financial_checked | drop | 447 | 0 | 0 |
| financial_currency_present | t_claim_financial_checked | drop | 447 | 0 | 0 |
| financial_fx_rate_found | t_claim_financial_checked | drop | 447 | 0 | 0 |
| financial_incurred_identity | t_claim_financial_checked | warn | 447 | 0 | 0 |
| financial_amounts_non_negative | t_claim_financial_checked | warn | 447 | 0 | 0 |
| financial_valued_at_valuation_date | t_claim_financial_checked | warn | 447 | 0 | 0 |

Dropped records: 0 on every flow. All 22 design expectations report metrics in the event log (session 24's `<table>_checked` views work as intended). No expectation was changed. Nothing to report to Gate 2 from the expectation counts.

## Attempts

| n | update | result | errors | fix |
|---|---|---|---|---|
| 1 | 918c1a8e-1742-44de-9236-d88d39e36a70 | stable | none | none |

## Recorded for destroy (`docs/resources/created.json`)

* Bundle `data-pipelines` (role pipeline, target dev).
* 11 tables: the 7 transform tables and 4 published tables above.
