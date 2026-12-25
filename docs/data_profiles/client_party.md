# Profile: crb_we_di_dev.raw.client_party

* Rows: 48 | Size: 1988 bytes | Files: 1 | Figures: exact
* Grain: one row per client party | Primary key: `party_id` (verified by pattern C: 0 duplicate groups) | Role: dimension
* Update cadence: static (one load). DESCRIBE HISTORY data commits: 2 (CREATE OR REPLACE TABLE, WRITE), last data write 2026-12-20 14:42 UTC, 0 h apart. information_schema `last_altered` 2026-12-20 19:47 UTC.
* System: Claims and policy sources. Table type MANAGED (Delta), no clustering or partitioning, no declared constraints.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| party_id | bigint | 0.0 | 48 | 1.0 | key | referenced by loss_claims.client_party_id |
| global_party_id | bigint | 0.0 | 47 | 0.979 | dimension | not unique (one value on 2 rows) |
| party_name | string | 0.0 | 48 | 1.0 | text | sensitive (values withheld); avg length 28.1 |
| is_broker_office | boolean | 0.0 | 2 | 0.042 | dimension | candidate exclusion flag |

## Value distributions
* party_id: min 1, max 9003. global_party_id: min 1001, max 9003.
* is_broker_office: false 45, true 3.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| party_id | referenced by crb_we_di_dev.published.loss_claims.client_party_id (5 of 48 keys unreferenced, 0.1042) | 0.0 | many_to_one (from loss_claims) |

## Coded values
* is_broker_office: false 45, true 3. meaning: not confirmed.

## Lineage
upstream_tables 0, downstream_tables 8, entity_types 3, last_seen 2026-12-25.

## Usage
queries_30d 63, users_30d 2 (55 distinct query shapes). Common join columns: party_id. Common filter columns: party_id, global_party_id.

## Data quality flags
* global_party_id is not unique (47 values on 48 rows); do not use it as a key.
* 5 parties have no claim; a count of clients differs from a count of clients with claims.

## Materialization signals
none.
