# Profile: crb_we_marine_uat.dev_ethan_lee_published_v2.dim_client

* Rows: 48 | Type: MATERIALIZED_VIEW | Figures: exact
* Grain: one row per local client party | Primary key: client_party_id (verified by pattern C: 0 duplicates) | Role: dimension
* Update cadence: materialized view refreshed by pipeline de_pipeline; last pipeline update 2026-12-23 03:10 UTC (DESCRIBE HISTORY not supported on materialized views)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| client_party_id | bigint | 0.0 | 48 | 1.0 | key | Range 1–9,003 |
| client_name | string | 0.0 | 48 | 1.0 | dimension | sensitive (values withheld) |
| global_party_id | bigint | 0.0 | 47 | 0.9792 | dimension | Reference only; 2 parties share one global id |
| is_broker_office | boolean | 0.0 | 2 | 0.0417 | dimension | |

## Value distributions
| column | values |
|---|---|
| is_broker_office | False 45, True 3 |

global_party_id range: 1,001–9,003. `client_name` has 48 distinct values, avg length 28.1 — values withheld (sensitive).

## Keys and joins

dim_client is the right (dimension) side of these joins:

| left table | left column | orphan_rate | unreferenced_rate | verified_cardinality |
|---|---|---|---|---|
| claim_loss | client_party_id | 0.0 (0/670) | 0.1042 (5/48) | many_to_one |
| policy_loss_ratio | client_party_id | 0.0 (0/219) | 0.0833 (4/48) | many_to_one |
| dim_policy | client_party_id | 0.0 (0/219) | 0.0833 (4/48) | many_to_one |
| claim_loss_by_client_year_currency | client_party_id | 0.0 (0/220) | 0.1042 (5/48) | many_to_one |

5 clients have no claims (unreferenced from claim_loss); 4 have no policies (unreferenced from dim_policy). 3 are broker offices.

## Coded values
| column | values |
|---|---|
| is_broker_office | False (45), True (3) |

## Lineage
Upstream tables: 2, downstream tables: 2, entity types: 3, last seen: 2026-12-23 03:16 UTC.

## Usage
Queries (30d): 4, users (30d): 2. Common join/filter columns: skipped (usage sample not diverse: 2 distinct query shapes).

## Data quality flags
* 2 parties share one global_party_id (47 distinct vs 48 rows).

## Materialization signals
None (48 rows).
