# Profile: crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio

Session 28 (wave d7, run 162490894450534). Published layer, built by the project pipeline (materialized view).

* Rows: 219 | Size: not available (DESCRIBE DETAIL: EXPECT_TABLE_NOT_VIEW on a materialized view) | Files: not available | Figures: exact
* Grain: one row per marine cargo policy (premium and claims to the 2026-12-20 valuation date, USD) | Primary key: policy_id (verified by pattern C: 0 duplicates); policy_number is also unique | Role: fact (policy-grain, premium carrier)
* Update cadence: refreshed by the pipeline update on demand (refresh schedule MANUAL), last refresh 2026-12-25T16:51Z (DESCRIBE TABLE EXTENDED; DESCRIBE HISTORY is not supported on materialized views)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| policy_id | int | 0.0 | 219 | 1.0 | key | Synthetic PAS policy identifier |
| policy_number | string | 0.0 | 219 | 1.0 | key (alternate) | Canonical policy/programme-year reference |
| underwriting_year | int | 0.0 | 6 | 0.0274 | dimension | Equals year(inception) on every row |
| class_of_business | string | 0.0 | 1 | 0.0046 | dimension | Only `cargo` |
| inception | date | 0.0 | 6 | 0.0274 | date | Policy inception date (1 January of the year) |
| expiration | date | 0.0 | 6 | 0.0274 | date | Inclusive expiry date (31 December of the year) |
| is_immature | boolean | 0.0 | 2 | 0.0091 | dimension | true for underwriting years 2025 and 2026 (design: year >= year(valuation date) - 1) |
| valuation_date | date | 0.0 | 1 | 0.0046 | date | 2026-12-20 |
| written_premium_usd | decimal(38,6) | 0.0 | 3 | 0.0137 | measure | Written premium, USD |
| earned_premium_usd | decimal(38,6) | 0.0 | 4 | 0.0183 | measure | Earned premium to the valuation date, USD |
| paid_usd | decimal(38,6) | 0.0 | 209 | 0.9543 | measure | Sum of claim_financials.paid_usd for the policy |
| outstanding_usd | decimal(38,6) | 0.0 | 3 | 0.0137 | measure | Sum of claim_financials.outstanding_usd |
| recoveries_usd | decimal(38,6) | 0.0 | 1 | 0.0046 | measure | 0 on every row |
| ace_incurred_usd | decimal(38,6) | 0.0 | 109 | 0.4977 | measure | Incurred expense (design: `ace_incurred` from `incurred_expense`), USD; <= incurred_usd on every row; > 0 on 208 rows |
| incurred_usd | decimal(38,6) | 0.0 | 209 | 0.9543 | measure | paid_usd + outstanding_usd - recoveries_usd on every row (checked) |
| claim_count | bigint | 0.0 | 5 | 0.0228 | measure | Distinct claims on the policy |
| loss_ratio | decimal(38,6) | 0.0 | 209 | 0.9543 | measure (ratio, non-additive) | incurred_usd / earned_premium_usd on every row (checked, tolerance 1e-6) |

No column is sensitive under the deep EDA rules.

## Value distributions
* underwriting_year: 2023 (44), 2024 (44), 2025 (44), 2022 (43), 2021 (42), 2026 (2).
* class_of_business: cargo (219).
* inception: 2021-01-01 .. 2026-01-01 (6 values, same counts as underwriting_year); expiration: 2021-12-31 .. 2026-12-31.
* is_immature: false (173: years 2021-2024), true (46: years 2025 and 2026).
* valuation_date: 2026-12-20 (219).
* written_premium_usd: 500,000 (214), 1,000,000 (4), 25,000,000 (1).
* earned_premium_usd: 500,000 (212), 1,000,000 (4), 484,931.506849 (2; the 2026 policies, earned to 2026-12-20), 25,000,000 (1). Total 135,969,863.01.
* paid_usd: min 0, max 20,431,374.50, avg 114,879.32. Total 25,158,569.99.
* outstanding_usd: 0 (217), 25,400 (1), 50,000 (1). Total 75,400.
* ace_incurred_usd: min 0, max 11,774.50, avg 616.93. Total 135,106.75.
* incurred_usd: min 0, max 20,431,374.50, avg 115,223.61. Total 25,233,969.99.
* claim_count: 1 (201), 0 (10), 3 (4), 2 (3), 4 (1). Total 223.
* loss_ratio: min 0, max 0.817255, avg 0.043365 (an average of ratios; not the portfolio ratio, which is 0.185585).

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| policy_id | (referenced by) claim_financials.policy_id | 0.0 (claim_financials side) | many_to_one from claim_financials (max 8 rows per policy) |
| underwriting_year, class_of_business | loss_ratio_by_year_class (row_type = 'class') | 0.0 | many_to_one (aggregate table; see data_model_summary.md) |

Unreferenced keys: 10 of 219 policies have no claim (claim_count 0); keep them, they carry premium.

## Coded values
* class_of_business: `cargo` (219). meaning: marine cargo (table comment). No hull and machinery or marine liability rows (term class_of_business.md).
* is_immature: `false` (173), `true` (46). meaning: underwriting year 2025 or later at the 2026-12-20 valuation date (pipeline design, decision immature_years).

## Lineage
upstream_tables 3, downstream_tables 1, entity types 1, last_seen 2026-12-25 16:51 UTC (system.access.table_lineage, 90 days).

## Usage
queries_30d 1, users_30d 1. Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shape). The table was created today.

## Data quality flags
* One class of business only (cargo).
* recoveries_usd is 0 on every row.
* loss_ratio is a per-row ratio: never SUM or AVG it for a group; recompute as sum(incurred_usd) / sum(earned_premium_usd).
* Totals reconcile exactly with claim_financials (paid, outstanding, incurred, 223 claims) and with every row_type of loss_ratio_by_year_class.

## Materialization signals
None beyond the fan_out note: premium lives at this grain; joining claim_financials to it repeats premium per claim row.
