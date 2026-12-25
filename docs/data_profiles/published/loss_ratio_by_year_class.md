# Profile: crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.loss_ratio_by_year_class

Session 28 (wave d7, run 162490894450534). Published layer, built by the project pipeline (materialized view). This is the requested report table: loss ratio by underwriting year and class of business with year totals and a portfolio total.

* Rows: 13 | Size: not available (DESCRIBE DETAIL: EXPECT_TABLE_NOT_VIEW on a materialized view) | Files: not available | Figures: exact
* Grain: one row per (row_type, underwriting_year, class_of_business): 6 `class` rows (year x class), 6 `year_total` rows (class_of_business null), 1 `portfolio_total` row (year and class null) | Primary key: row_type, underwriting_year, class_of_business (verified by pattern C: 0 duplicates; nulls are part of the key) | Role: aggregate (pre-summarized report)
* Update cadence: refreshed by the pipeline update on demand (refresh schedule MANUAL), last refresh 2026-12-25T16:51Z (DESCRIBE TABLE EXTENDED; DESCRIBE HISTORY is not supported on materialized views)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| row_type | string | 0.0 | 3 | 0.2308 | key / dimension | class, year_total, portfolio_total |
| underwriting_year | int | 0.0769 | 6 | 0.4615 | key / dimension | Null only on the portfolio_total row |
| class_of_business | string | 0.5385 | 1 | 0.0769 | key / dimension | `cargo` on class rows; null on total rows |
| is_immature | boolean | 0.0769 | 2 | 0.1538 | dimension | true for 2025 and 2026; null on portfolio_total |
| valuation_date | date | 0.0 | 1 | 0.0769 | date | 2026-12-20 |
| policy_count | bigint | 0.0 | 5 | 0.3846 | measure | Policies in the group |
| written_premium_usd | decimal(38,6) | 0.0 | 5 | 0.3846 | measure | Written premium, USD |
| earned_premium_usd | decimal(38,6) | 0.0 | 5 | 0.3846 | measure | Earned premium to the valuation date, USD |
| paid_usd | decimal(38,6) | 0.0 | 7 | 0.5385 | measure | Paid, USD |
| outstanding_usd | decimal(38,6) | 0.0 | 2 | 0.1538 | measure | Outstanding, USD |
| recoveries_usd | decimal(38,6) | 0.0 | 1 | 0.0769 | measure | 0 on every row |
| ace_incurred_usd | decimal(38,6) | 0.0 | 7 | 0.5385 | measure | Incurred expense, USD |
| incurred_usd | decimal(38,6) | 0.0 | 7 | 0.5385 | measure | Incurred, USD |
| claim_count | bigint | 0.0 | 5 | 0.3846 | measure | Claims in the group |
| loss_ratio | decimal(38,6) | 0.0 | 7 | 0.5385 | measure (ratio, non-additive) | incurred_usd / earned_premium_usd on every row (checked) |

No column is sensitive under the deep EDA rules.

## Value distributions
The table is small; the class rows (year_total rows carry the same figures, as there is one class):

| underwriting_year | is_immature | policy_count | earned_premium_usd | incurred_usd | claim_count | loss_ratio |
|---|---|---|---|---|---|---|
| 2021 | false | 42 | 45,500,000.00 | 21,085,658.35 | 43 | 0.463421 |
| 2022 | false | 43 | 22,000,000.00 | 770,771.35 | 43 | 0.035035 |
| 2023 | false | 44 | 22,500,000.00 | 1,057,959.44 | 45 | 0.047020 |
| 2024 | false | 44 | 22,500,000.00 | 1,468,494.77 | 46 | 0.065266 |
| 2025 | true | 44 | 22,500,000.00 | 851,086.08 | 46 | 0.037826 |
| 2026 | true | 2 | 969,863.01 | 0.00 | 0 | 0.000000 |
| portfolio_total | null | 219 | 135,969,863.01 | 25,233,969.99 | 223 | 0.185585 |

* outstanding_usd: 0 (10 rows), 75,400 (3 rows: 2024 class, 2024 year_total, portfolio_total).
* ace_incurred_usd: portfolio total 135,106.75.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| underwriting_year, class_of_business (row_type = 'class') | (referenced by) policy_loss_ratio | 0.0 | many_to_one from policy_loss_ratio (max 44 policies per key) |

The class rows equal a GROUP BY underwriting_year, class_of_business over policy_loss_ratio on policy_count, earned_premium_usd, incurred_usd and claim_count (checked, 0 differences on 6 keys).

## Coded values
* row_type: `class` (6), `year_total` (6), `portfolio_total` (1). meaning: stated in the table comment (class | year_total | portfolio_total).
* class_of_business: `cargo` (6), null (7). meaning: marine cargo; null = total row.
* is_immature: `false` (8), `true` (4), null (1: portfolio_total).

## Lineage
upstream_tables 1, downstream_tables 0, entity types 1, last_seen 2026-12-25 16:51 UTC (system.access.table_lineage, 90 days).

## Usage
queries_30d 1, users_30d 1. Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shape). The table was created today.

## Data quality flags
* Mixed grain: summing any measure over all rows triples it (class + year_total + portfolio_total each hold the full total). Always filter row_type, or build metric views on policy_loss_ratio and let the metric view aggregate.
* One class of business only; year_total rows duplicate class rows.
* loss_ratio is a ratio: never sum or average it.

## Materialization signals
None. It is already an aggregate; a metric view on policy_loss_ratio reproduces it.
