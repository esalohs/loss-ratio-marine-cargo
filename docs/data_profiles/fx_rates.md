# Profile: crb_we_di_dev.raw.fx_rates

* Rows: 30312 | Size: 26564 bytes | Files: 8 | Figures: exact
* Grain: one row per currency, rate type and effective date | Primary key: currency_code, rate_type, effective_date (verified by pattern C: 0 duplicate keys, 0 null key rows) | Role: reference
* Update cadence: static batch load (data commits CREATE OR REPLACE TABLE, WRITE; 2 data commits, all on 2026-12-20), last data write 2026-12-20 (DESCRIBE HISTORY)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| currency_code | string | 0.0 | 3 | 0.0001 | key |  |
| rate_type | string | 0.0 | 4 | 0.0001 | key |  |
| effective_date | date | 0.0 | 2526 | 0.0833 | key |  |
| rate_to_usd | decimal(19,8) | 0.0 | 9 | 0.0003 | dimension | conversion factor to USD |

## Value distributions

* `effective_date`: min 2020-01-01, max 2026-11-30; each of the 12 (rate_type, currency_code) pairs has 2,526 daily rows over that range
* `rate_to_usd`: min 1.00000000, max 1.27254000, avg 1.12

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| currency_code (as of effective_date, rate_type = 'ECLIPSE') | transform.stg__eclipse_loss.CurrencyCode as of MovementDate (stg_movement_fx_eclipse, to right) | 0.992 (unreferenced) | many_to_one |
| currency_code (as of effective_date, rate_type = 'ECLIPSE') | published.loss_claims_financial_detail.currency_code as of valued_as_of (financial_detail_valuation_fx_eclipse, to right) | 0.9996 (unreferenced) | many_to_one |

## Coded values

Every non-sensitive column with fewer than 20 distinct short values (this covers the columns named under `## Values from EDA` in docs/semantics/). Meanings: not confirmed unless stated.

* `currency_code`: USD (10104), GBP (10104), EUR (10104) - meaning: ISO 4217 currency codes
* `rate_type`: ECLIPSE (7578), CLOSE (7578), CRRNT (7578), AVG (7578) - meaning: not confirmed (which rate type the loss ratio uses is open question 3 in docs/scope/proposed_scope.md)

## Lineage

upstream_tables: 0, downstream_tables: 3, entity_types: 3, last_seen: 2026-12-22 (system.access.table_lineage, last 90 days, counts only)

## Usage

queries_30d: 86, users_30d: 2 (system.query.history, word-boundary rlike). Common join/filter columns: `currency_code`, `rate_type`, `effective_date`

## Declared constraints

none (information_schema.table_constraints returned 0 rows)

## Data quality flags

* Rates end 2026-11-30, 20 days before the claim valuation date 2026-12-20; an as-of lookup at valuation uses the 2026-11-30 rate.
* `rate_to_usd` has only 9 distinct values across 30,312 rows: rates are near constant (synthetic or test data likely).
* USD rows exist (USD to USD), so USD claims need no special case in the join.

## Materialization signals

`filter_columns`: `rate_type`, `currency_code`.
