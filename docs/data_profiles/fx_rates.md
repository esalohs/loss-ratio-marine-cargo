# Profile: crb_we_di_dev.raw.fx_rates

* Rows: 30312 | Size: 26564 bytes | Files: 8 | Figures: exact
* Grain: one row per currency, rate type and effective date | Primary key: (`currency_code`, `rate_type`, `effective_date`) (verified by pattern C: 0 duplicate groups) | Role: reference (dated lookup)
* Update cadence: static (one load). DESCRIBE HISTORY data commits: 2 (CREATE OR REPLACE TABLE, WRITE), last data write 2026-12-20 14:42 UTC, 0 h apart. information_schema `last_altered` 2026-12-20 16:28 UTC.
* System: Claims and policy sources. Table type MANAGED (Delta), no clustering or partitioning, no declared constraints.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| currency_code | string | 0.0 | 3 | 0.0001 | key | |
| rate_type | string | 0.0 | 4 | 0.0001 | key | |
| effective_date | date | 0.0 | 2526 | 0.083 | key, date | as-of column |
| rate_to_usd | decimal(19,8) | 0.0 | 9 | 0.0003 | measure | multiply native amount to get USD (assumed from the name; not confirmed) |

## Value distributions
* currency_code: USD 10104, GBP 10104, EUR 10104.
* rate_type: ECLIPSE 7578, CLOSE 7578, CRRNT 7578, AVG 7578.
* effective_date: 2020-01-01..2026-11-30 (2526 dates, daily).
* rate_to_usd: 9 values, min 1.00000000, max 1.27254000, avg 1.12; 1.00000000 on 10104 rows (USD); the other 8 values have 2526 rows each (one rate per currency and rate type, constant over time).

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| currency_code, effective_date (rate_type = 'ECLIPSE') | as-of target of loss_claims_financial_detail.currency_code / valued_as_of | 0.0 | many_to_one (one rate per left row) |
| currency_code, effective_date (rate_type = 'ECLIPSE') | as-of target of pas_policy.currency_code / inception (GBP, EUR unreferenced: 2 of 3) | 0.0 | many_to_one |

The join on currency_code alone is many_to_many (2526 dates x 4 rate types per currency); always fix rate_type and use the as-of date.

## Coded values
* rate_type: `ECLIPSE` 7578, `CLOSE` 7578, `CRRNT` 7578, `AVG` 7578. meaning: not confirmed (which type to use is an open Gate 1 question; ECLIPSE was used for the as-of measurement because claims_stats_policy_summary uses it).
* currency_code: `USD`, `GBP`, `EUR` (10104 each).

## Lineage
upstream_tables 0, downstream_tables 5, entity_types 3, last_seen 2026-12-25.

## Usage
queries_30d 87, users_30d 2 (76 distinct query shapes). Common join columns: currency_code, effective_date, rate_type. Common filter columns: none.

## Data quality flags
* Rates end at 2026-11-30, before the 2026-12-20 valuation date: an as-of lookup picks 2026-11-30; an exact-date join would find nothing.
* Each currency and rate type has one constant rate, which matches the request for a single fixed rate per currency.

## Materialization signals
none (small reference table).
