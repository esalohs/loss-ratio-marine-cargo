# Profile: crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.excluded_records

Session 28 (wave d7, run 162490894450534). Published layer, built by the project pipeline (materialized view).

* Rows: 0 | Size: not available (DESCRIBE DETAIL: EXPECT_TABLE_NOT_VIEW on a materialized view) | Files: not available | Figures: exact
* Grain: one row per (source_table, record_id, rule) (table comment) | Primary key: source_table, record_id, rule (pattern C ran: 0 duplicates, trivially, on 0 rows; not proven on data) | Role: exceptions list (excluded or flagged records with a plain-language reason)
* Update cadence: refreshed by the pipeline update on demand (refresh schedule MANUAL), last refresh 2026-12-25T16:51Z (DESCRIBE TABLE EXTENDED; DESCRIBE HISTORY is not supported on materialized views)

## Columns
The table is empty, so null rates and distinct counts are not measurable.

| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| source_table | string | n/a (0 rows) | 0 | n/a | key / dimension | Source table of the excluded record |
| record_id | string | n/a (0 rows) | 0 | n/a | key | Record identifier in the source table |
| policy_id | bigint | n/a (0 rows) | 0 | n/a | fk | Policy of the record; bigint here, int in policy_loss_ratio (cast when joining) |
| claim_id | bigint | n/a (0 rows) | 0 | n/a | fk | Claim of the record |
| underwriting_year | int | n/a (0 rows) | 0 | n/a | dimension | |
| rule | string | n/a (0 rows) | 0 | n/a | key / dimension | Rule that excluded or flagged the record |
| action | string | n/a (0 rows) | 0 | n/a | dimension | Excluded or flagged |
| reason | string | n/a (0 rows) | 0 | n/a | text | Plain-language reason; treat as free text (values withheld if rows appear) |

## Value distributions
None (0 rows).

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| policy_id | policy_loss_ratio.policy_id | not measurable (0 rows) | not verified (pattern G returned 0 matched keys) |
| claim_id | claim_financials.claim_id (not unique there: 2 rows per claim; aggregate claim_financials to claim_id first) | not measurable (0 rows) | not verified |

## Coded values
None observed (0 rows). The rule names and actions are defined in docs/design/pipeline_design.md, not in the data.

## Lineage
upstream_tables 6, downstream_tables 0, entity types 1, last_seen 2026-12-25 16:51 UTC (system.access.table_lineage, 90 days).

## Usage
queries_30d 1, users_30d 1. Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shape). The table was created today.

## Data quality flags
* 0 rows: every exclusion and flag rule passed on all source rows (session 25: quarantines 0, expectations 0 failed). The request asks to "list separately any records you excluded and why"; the answer today is "none".
* Joins from this table cannot be proven on data; do not set rely.at_most_one_match on them.

## Materialization signals
None.
