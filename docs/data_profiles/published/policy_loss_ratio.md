# Profile: crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio

* Rows: 219 | Type: MATERIALIZED_VIEW | Figures: exact
* Grain: one row per policy | Primary key: policy_id (verified by pattern C: 0 duplicates) | Role: fact
* Update cadence: materialized view refreshed by pipeline de_pipeline; last pipeline update 2026-12-23 03:10 UTC (DESCRIBE HISTORY not supported on materialized views)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| policy_id | bigint | 0.0 | 219 | 1.0 | key | |
| policy_number | string | 0.0 | 219 | 1.0 | dimension | avg length 8.0 |
| underwriting_year | int | 0.0 | 6 | 0.0274 | dimension | 2021–2026 |
| client_party_id | bigint | 0.0 | 44 | 0.2009 | fk | |
| conveyance | string | 0.0 | 1 | 0.0046 | dimension | 'unknown' |
| premium_currency_code | string | 0.0 | 1 | 0.0046 | dimension | USD |
| gross_premium | decimal(19,4) | 0.0 | 3 | 0.0137 | measure | original currency |
| gross_premium_usd | decimal(19,4) | 0.0 | 3 | 0.0137 | measure | = gross_premium (all USD) |
| incurred_gross_usd | decimal(29,4) | 0.0 | 209 | 0.9543 | measure | |
| incurred_net_usd | decimal(29,4) | 0.0 | 209 | 0.9543 | measure | = gross today (recoveries 0) |
| paid_usd | decimal(29,4) | 0.0 | 209 | 0.9543 | measure | |
| incurred_gross_ex_ga_usd | decimal(29,4) | 0.0 | 209 | 0.9543 | measure | |
| incurred_net_ex_ga_usd | decimal(29,4) | 0.0 | 209 | 0.9543 | measure | |
| paid_ex_ga_usd | decimal(29,4) | 0.0 | 209 | 0.9543 | measure | |
| incurred_gross_ga_usd | decimal(29,4) | 0.0 | 2 | 0.0091 | measure | |
| incurred_net_ga_usd | decimal(29,4) | 0.0 | 2 | 0.0091 | measure | |
| paid_ga_usd | decimal(29,4) | 0.0 | 2 | 0.0091 | measure | |
| claim_count | bigint | 0.0 | 5 | 0.0228 | measure | |
| fx_rate_type | string | 0.0 | 1 | 0.0046 | dimension | ECLIPSE |
| fx_rate_date | date | 0.0 | 1 | 0.0046 | date | 2026-11-30 |
| valuation_date | date | 0.0 | 1 | 0.0046 | date | 2026-12-20 |

## Value distributions
| column | values |
|---|---|
| underwriting_year | 2023 44, 2025 44, 2024 44, 2022 43, 2021 42, 2026 2 |
| conveyance | unknown (219) |
| premium_currency_code | USD (219) |
| gross_premium | 500,000 (214), 1,000,000 (4), 25,000,000 (1); sum 136,000,000 |
| incurred_gross_ga_usd | 0 (218), 91,000 (1) |
| claim_count | 1 (201), 0 (10), 3 (4), 2 (3), 4 (1) |
| fx_rate_type | ECLIPSE (219) |
| fx_rate_date | 2026-11-30 (219) |
| valuation_date | 2026-12-20 (219) |

Numeric ranges: incurred_gross_usd 0–20,431,374.50 (sum 25,233,969.99); gross_premium_usd sum 136,000,000. 10 policies have claim_count = 0.

## Keys and joins
| column | references | orphan_rate | unreferenced_rate | verified_cardinality |
|---|---|---|---|---|
| policy_id | dim_policy.policy_id | 0.0 (0/219) | 0.0 (0/219) | one_to_one |
| client_party_id | dim_client.client_party_id | 0.0 (0/219) | 0.0833 (4/48) | many_to_one |

policy_loss_ratio is the right side of:

| left table | left column | orphan_rate | unreferenced_rate | verified_cardinality |
|---|---|---|---|---|
| claim_loss | policy_id | 0.0 (0/670) | 0.0456 (10/219) | many_to_one |

## Coded values
| column | values |
|---|---|
| conveyance | unknown (219); meaning: not available in any source |
| premium_currency_code | USD (219) |

## Consistency cross-checks
* `sum(incurred_gross_usd)` = 25,233,969.99, matches `sum(incurred_gross_usd)` from claim_loss.
* `claim_count` matches `count(distinct claim_id)` from claim_loss per policy: 0 mismatches.
* `client_party_id` and `underwriting_year` match dim_policy on every row (0 mismatches).

## Lineage
Upstream tables: 3, downstream tables: 0, entity types: 2, last seen: 2026-12-23 03:16 UTC.

## Usage
Queries (30d): 3, users (30d): 2. Common join/filter columns: skipped (usage sample not diverse: 3 distinct query shapes).

## Data quality flags
* 10 policies have claim_count = 0 and incurred = 0 (policies without claims).
* `conveyance` is always 'unknown'.
* All GA columns are 0 except 1 policy (91,000 USD).

## Materialization signals
None (219 rows).
