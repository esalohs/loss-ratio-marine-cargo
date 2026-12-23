# Profile: crb_we_marine_uat.dev_ethan_lee_published_v2.dim_policy

* Rows: 219 | Type: MATERIALIZED_VIEW | Figures: exact
* Grain: one row per PAS policy | Primary key: policy_id (verified by pattern C: 0 duplicates) | Role: dimension
* Update cadence: materialized view refreshed by pipeline de_pipeline; last pipeline update 2026-12-23 03:10 UTC (DESCRIBE HISTORY not supported on materialized views)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| policy_id | bigint | 0.0 | 219 | 1.0 | key | Range 12,021–500,199 |
| policy_number | string | 0.0 | 219 | 1.0 | dimension | avg length 8.0 |
| inception | date | 0.0 | 6 | 0.0274 | date | 2021-01-01 to 2026-01-01 |
| expiration | date | 0.0 | 6 | 0.0274 | date | 2021-12-31 to 2026-12-31 |
| underwriting_year | int | 0.0 | 6 | 0.0274 | dimension | year(inception), 2021–2026 |
| currency_code | string | 0.0 | 1 | 0.0046 | dimension | USD only |
| hereto_share_pct | decimal(9,4) | 0.0 | 1 | 0.0046 | measure | 100.0000 for all |
| gross_premium | decimal(19,4) | 0.0 | 3 | 0.0137 | measure | |
| client_party_id | bigint | 0.0 | 44 | 0.2009 | fk | |
| client_attribution | string | 0.0 | 2 | 0.0091 | dimension | |

## Value distributions
| column | values |
|---|---|
| inception | 2025-01-01 (44), 2023-01-01 (44), 2024-01-01 (44), 2022-01-01 (43), 2021-01-01 (42), 2026-01-01 (2) |
| underwriting_year | 2025 44, 2024 44, 2023 44, 2022 43, 2021 42, 2026 2 |
| currency_code | USD 219 |
| hereto_share_pct | 100.0000 (219) |
| gross_premium | 500,000 (214), 1,000,000 (4), 25,000,000 (1); sum 136,000,000 |
| client_attribution | claim_client (209), insured_name (10) |

## Keys and joins
| column | references | orphan_rate | unreferenced_rate | verified_cardinality |
|---|---|---|---|---|
| client_party_id | dim_client.client_party_id | 0.0 (0/219) | 0.0833 (4/48) | many_to_one |

dim_policy is the right (dimension) side of:

| left table | left column | orphan_rate | unreferenced_rate | verified_cardinality |
|---|---|---|---|---|
| claim_loss | policy_id | 0.0 (0/670) | 0.0456 (10/219) | many_to_one |
| policy_loss_ratio | policy_id | 0.0 (0/219) | 0.0 (0/219) | one_to_one |

10 policies have no claims (unreferenced from claim_loss); all 219 have a policy_loss_ratio row.

## Coded values
| column | values |
|---|---|
| currency_code | USD (219) |
| client_attribution | claim_client (209): client from the policy's claims; insured_name (10): matched by insured name for policies without claims |

## Lineage
Upstream tables: 4, downstream tables: 3, entity types: 3, last seen: 2026-12-23 03:16 UTC.

## Usage
Queries (30d): 4, users (30d): 2. Common join/filter columns: skipped (usage sample not diverse: 2 distinct query shapes).

## Data quality flags
* 2 policies have inception 2026-01-01 with gross_premium among the larger values — verify whether these are real or test policies.

## Materialization signals
None (219 rows).
