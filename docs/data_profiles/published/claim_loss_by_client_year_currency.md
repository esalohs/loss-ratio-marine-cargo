# Profile: crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss_by_client_year_currency

* Rows: 220 | Type: MATERIALIZED_VIEW | Figures: exact
* Grain: one row per client, underwriting year and currency (the control's grain) | Primary key: (client_party_id, underwriting_year, currency_code) (verified by pattern C: 0 duplicates) | Role: fact (aggregated)
* Update cadence: materialized view refreshed by pipeline de_pipeline; last pipeline update 2026-12-23 03:10 UTC (DESCRIBE HISTORY not supported on materialized views)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| client_id | string | 0.0 | 43 | 0.1955 | dimension | String form of client_party_id (0 mismatches) |
| client_party_id | bigint | 0.0 | 43 | 0.1955 | fk | |
| underwriting_year | int | 0.0 | 5 | 0.0227 | dimension | 2021–2025 |
| currency_code | string | 0.0 | 3 | 0.0136 | dimension | |
| incurred | decimal(28,2) | 0.0 | 220 | 1.0 | measure | Native currency |
| paid | decimal(28,2) | 0.0 | 220 | 1.0 | measure | Native currency |
| outstanding | decimal(28,2) | 0.0 | 3 | 0.0136 | measure | Native currency |
| claim_count | bigint | 0.0 | 2 | 0.0091 | measure | |

## Value distributions
| column | values |
|---|---|
| underwriting_year | 2025 45, 2024 45, 2023 44, 2022 43, 2021 43 |
| currency_code | USD 80, GBP 77, EUR 63 |
| outstanding | 0.00 (218), 50,000.00 (1), 20,000.00 (1) |
| claim_count | 1 (216), 2 (4) |

Numeric ranges: incurred 0–20,110,150 (sum 24,668,994); paid 0–20,110,150 (sum 24,598,994); outstanding 0–50,000 (sum 70,000).

## Keys and joins
| column | references | orphan_rate | unreferenced_rate | verified_cardinality |
|---|---|---|---|---|
| client_party_id | dim_client.client_party_id | 0.0 (0/220) | 0.1042 (5/48) | many_to_one |

## Coded values
| column | values |
|---|---|
| currency_code | USD (80), GBP (77), EUR (63) |

## Lineage
Upstream tables: 2, downstream tables: 0, entity types: 1, last seen: 2026-12-23 03:10 UTC.

## Usage
Queries (30d): 2, users (30d): 2. Common join/filter columns: skipped (usage sample not diverse: 2 distinct query shapes).

## Data quality flags
None.

## Materialization signals
None (220 rows, well under 10M).
