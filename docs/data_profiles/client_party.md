# Profile: crb_we_di_dev.raw.client_party

* Rows: 48 | Size: 1988 bytes | Files: 1 | Figures: exact
* Grain: one row per party | Primary key: party_id (verified by pattern C: 0 duplicate keys, 0 null key rows) | Role: dimension
* Update cadence: static batch load (data commits CREATE OR REPLACE TABLE, WRITE; 2 data commits, all on 2026-12-20), last data write 2026-12-20 (DESCRIBE HISTORY)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| party_id | bigint | 0.0 | 48 | 1.0 | key |  |
| global_party_id | bigint | 0.0 | 47 | 0.9792 | fk | not unique |
| party_name | string | 0.0 | 48 | 1.0 | text | sensitive (values withheld) |
| is_broker_office | boolean | 0.0 | 2 | 0.0417 | dimension |  |

## Value distributions

No numeric or date measures; ids are not summarised.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| party_id | published.loss_claims.client_party_id (loss_claims_to_client_party, to right) | 0.1042 (unreferenced) | many_to_one |
| global_party_id | published.loss_claims.client_party_id (loss_claims_to_client_party_global, to right, failed) | 0.1489 (unreferenced) | many_to_one |
| global_party_id | transform.stg__eclipse_loss.GlobalClientId (stg_to_client_party_global, to right, failed) | 0.0851 (unreferenced) | many_to_many |
| party_id | transform.stg__eclipse_loss.GlobalClientId (stg_to_client_party, to right, failed) | 0.1667 (unreferenced) | many_to_one |

## Coded values

Every non-sensitive column with fewer than 20 distinct short values (this covers the columns named under `## Values from EDA` in docs/semantics/). Meanings: not confirmed unless stated.

* `is_broker_office`: False (45), True (3) - meaning: not confirmed

## Lineage

upstream_tables: 0, downstream_tables: 2, entity_types: 3, last_seen: 2026-12-22 (system.access.table_lineage, last 90 days, counts only)

## Usage

queries_30d: 54, users_30d: 2 (system.query.history, word-boundary rlike). Common join/filter columns: `party_id`, `is_broker_office`

## Declared constraints

none (information_schema.table_constraints returned 0 rows)

## Data quality flags

* `global_party_id` is not unique (47 distinct over 48 rows): never join on it.
* 3 rows are broker offices (`is_broker_office` true), not clients.
* The working client key is `loss_claims.client_party_id = party_id` (0 orphans); `stg__eclipse_loss.GlobalClientId` matches neither key cleanly.

## Materialization signals

`filter_columns`: `is_broker_office`.
