# Profile: crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss

* Rows: 670 | Type: MATERIALIZED_VIEW | Figures: exact
* Grain: one row per claim, currency and interest section | Primary key: (claim_id, currency_code, interest) (verified by pattern C: 0 duplicates) | Role: fact
* Update cadence: materialized view refreshed by pipeline de_pipeline; last pipeline update 2026-12-23 03:10 UTC (DESCRIBE HISTORY not supported on materialized views)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| claim_id | bigint | 0.0 | 223 | 0.3328 | fk | Stable claim surrogate; shared across participations/currencies |
| currency_code | string | 0.0 | 3 | 0.0045 | dimension | |
| interest | string | 0.0 | 3 | 0.0045 | dimension | cargo, expenses, general average |
| is_general_average | boolean | 0.0 | 2 | 0.003 | dimension | |
| underwriting_year | int | 0.0 | 5 | 0.0075 | dimension | 2021–2025 |
| client_party_id | bigint | 0.0 | 43 | 0.0642 | fk | Synthetic party identifier |
| conveyance | string | 0.0 | 1 | 0.0015 | dimension | 'unknown' (no source available) |
| claim_status_code | string | 0.0 | 2 | 0.003 | dimension | |
| policy_id | bigint | 0.0 | 209 | 0.3119 | fk | |
| paid | decimal(19,4) | 0.0 | 265 | 0.3955 | measure | original currency |
| outstanding | decimal(19,4) | 0.0 | 4 | 0.006 | measure | original currency |
| incurred_gross | decimal(19,4) | 0.0 | 266 | 0.397 | measure | original currency |
| recoveries | decimal(19,4) | 0.0 | 1 | 0.0015 | measure | 0 today |
| incurred_net | decimal(19,4) | 0.0 | 266 | 0.397 | measure | = gross − recoveries (original currency) |
| paid_usd | decimal(19,4) | 0.0 | 331 | 0.494 | measure | |
| outstanding_usd | decimal(19,4) | 0.0 | 5 | 0.0075 | measure | |
| incurred_gross_usd | decimal(19,4) | 0.0 | 332 | 0.4955 | measure | |
| recoveries_usd | decimal(19,4) | 0.0 | 1 | 0.0015 | measure | 0 today |
| incurred_net_usd | decimal(19,4) | 0.0 | 332 | 0.4955 | measure | |
| fx_rate_type | string | 0.0 | 1 | 0.0015 | dimension | ECLIPSE |
| fx_rate_date | date | 0.0 | 1 | 0.0015 | date | 2026-11-30 |
| fx_rate_to_usd | decimal(19,8) | 0.0 | 3 | 0.0045 | measure | |
| valuation_date | date | 0.0 | 1 | 0.0015 | date | 2026-12-20 |

## Value distributions
| column | values |
|---|---|
| currency_code | USD 250, GBP 231, EUR 189 |
| interest | expenses 224, cargo 223, general average 223 |
| is_general_average | False 447, True 223 |
| underwriting_year | 2025 138, 2024 137, 2023 134, 2021 132, 2022 129 |
| conveyance | unknown 670 |
| claim_status_code | Closed 664, Open 6 |
| recoveries | 0.0000 670 |
| recoveries_usd | 0.0000 670 |
| fx_rate_type | ECLIPSE 670 |
| fx_rate_date | 2026-11-30 670 |
| fx_rate_to_usd | 1.00 (250), 1.27 (231), 1.09 (189) |
| valuation_date | 2026-12-20 670 |

Numeric ranges: paid 0–20,000,000 (sum 24,598,994); outstanding 0–49,000 (sum 70,000); incurred_gross 0–20,000,000 (sum 24,668,994); paid_usd sum 25,158,569.99; incurred_gross_usd sum 25,233,969.99.

## Keys and joins
| column | references | orphan_rate | unreferenced_rate | verified_cardinality |
|---|---|---|---|---|
| policy_id | dim_policy.policy_id | 0.0 (0/670) | 0.0456 (10/219) | many_to_one |
| client_party_id | dim_client.client_party_id | 0.0 (0/670) | 0.1042 (5/48) | many_to_one |
| policy_id | policy_loss_ratio.policy_id | 0.0 (0/670) | 0.0456 (10/219) | many_to_one |

## Coded values
| column | values |
|---|---|
| currency_code | USD (250), GBP (231), EUR (189) |
| interest | expenses (224), cargo (223), general average (223) |
| claim_status_code | Closed (664), Open (6) |
| conveyance | unknown (670); meaning: not available in any source |

## Lineage
Upstream tables: 4, downstream tables: 1, entity types: 1, last seen: 2026-12-23 03:10 UTC.

## Usage
Queries (30d): 2, users (30d): 2. Common join/filter columns: skipped (usage sample not diverse: 2 distinct query shapes).

## Data quality flags
* `recoveries` and `recoveries_usd` are always 0 — no recovery data today.
* `conveyance` is always 'unknown' — no source for this dimension.
* 1 claim with non-zero GA amounts (USD, paid 91,000).
* 1 claim appears in multiple currencies.

## Materialization signals
None (670 rows, well under 10M).
