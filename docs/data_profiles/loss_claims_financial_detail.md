# Profile: crb_we_di_dev.published.loss_claims_financial_detail

* Rows: 447 | Size: n/a (materialized view: DESCRIBE DETAIL not supported) | Files: n/a | Figures: exact
* Grain: one row per claim party role relationship (claim participation), current as of the valuation date | Primary key: loss_claims_financial_detail_id (verified by pattern C: 0 duplicate keys, 0 null key rows) | Role: fact
* Update cadence: materialized view; DESCRIBE HISTORY not supported (EXPECT_TABLE_NOT_VIEW). Last refresh 2026-12-20 (information_schema.tables.last_altered); `etl_updated_date` is single-valued, consistent with one refresh

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| loss_claims_financial_detail_id | bigint | 0.0 | 447 | 1.0 | key |  |
| loss_claims_financial_detail_key | string | 0.0 | 447 | 1.0 | key (alternate) | sensitive (values withheld) |
| claim_id | bigint | 0.0 | 223 | 0.4989 | fk |  |
| claim_movement_settlement_id | bigint | 0.0 | 447 | 1.0 | fk |  |
| claim_party_role_relationship_id | bigint | 0.0 | 447 | 1.0 | fk |  |
| currency_code | string | 0.0 | 3 | 0.0067 | dimension |  |
| error_details | string | 0.0 | 1 | 0.0022 | dimension | single value (empty string) |
| consistency_grade | string | 0.0 | 1 | 0.0022 | dimension | single value |
| incurred_claim | decimal(18,2) | 0.0 | 436 | 0.9754 | measure |  |
| incurred_medical | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| incurred_expense | decimal(18,2) | 0.0 | 81 | 0.1812 | measure |  |
| incurred_total | decimal(18,2) | 0.0 | 447 | 1.0 | measure |  |
| paid_claim | decimal(18,2) | 0.0 | 436 | 0.9754 | measure |  |
| paid_medical | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| paid_expense | decimal(18,2) | 0.0 | 78 | 0.1745 | measure |  |
| paid_total | decimal(18,2) | 0.0 | 447 | 1.0 | measure |  |
| outstanding_claim | decimal(18,2) | 0.0 | 5 | 0.0112 | measure |  |
| outstanding_medical | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| outstanding_expense | decimal(18,2) | 0.0 | 3 | 0.0067 | measure |  |
| outstanding_total | decimal(18,2) | 0.0 | 5 | 0.0112 | measure |  |
| recovered_claim | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| recovered_medical | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| recovered_expense | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| recovered_total | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| is_inconsistent | boolean | 0.0 | 1 | 0.0022 | dimension | single value |
| is_current | boolean | 0.0 | 1 | 0.0022 | dimension | single value |
| valued_as_of | date | 0.0 | 1 | 0.0022 | date | single value |
| etl_updated_date | timestamp | 0.0 | 1 | 0.0022 | date | single value |

## Value distributions

* `incurred_claim`: min 0.00, max 12000000.00, avg 54916.57
* `incurred_medical`: min 0.00, max 0.00, avg 0.00
* `incurred_expense`: min 0.00, max 6000.00, avg 271.33
* `incurred_total`: min 0.00, max 12006000.00, avg 55187.91 (sum 24,668,994.00)
* `paid_claim`: min 0.00, max 12000000.00, avg 54764.45
* `paid_medical`: min 0.00, max 0.00, avg 0.00
* `paid_expense`: min 0.00, max 6000.00, avg 266.86
* `paid_total`: min 0.00, max 12006000.00, avg 55031.31 (sum 24,598,994.00)
* `outstanding_claim`: min 0.00, max 29400.00, avg 152.13
* `outstanding_medical`: min 0.00, max 0.00, avg 0.00
* `outstanding_expense`: min 0.00, max 600.00, avg 4.47
* `outstanding_total`: min 0.00, max 30000.00, avg 156.60 (sum 70,000.00)
* `recovered_claim`, `recovered_medical`, `recovered_expense`, `recovered_total`: min 0.00, max 0.00
* `valued_as_of`: min 2026-12-20, max 2026-12-20
* `etl_updated_date`: min 2026-12-20 14:44:02.453065, max 2026-12-20 14:44:02.453065

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| claim_id | published.loss_claims.claim_id (financial_detail_to_loss_claims, from left) | 0.0 (orphan) | many_to_one |
| currency_code | raw.fx_rates.currency_code as of valued_as_of, rate_type = 'ECLIPSE' (financial_detail_valuation_fx_eclipse, from left) | 0.0 (orphan) | many_to_one |

## Coded values

Every non-sensitive column with fewer than 20 distinct short values (this covers the columns named under `## Values from EDA` in docs/semantics/). Meanings: not confirmed unless stated.

* `currency_code`: USD (167), GBP (154), EUR (126) - meaning: not confirmed
* `error_details`: empty string (447) - meaning: not confirmed
* `consistency_grade`: High (447) - meaning: not confirmed
* `is_inconsistent`: False (447) - meaning: not confirmed
* `is_current`: True (447) - meaning: not confirmed

## Lineage

upstream_tables: 2, downstream_tables: 2, entity_types: 3, last_seen: 2026-12-22 (system.access.table_lineage, last 90 days, counts only)

## Usage

queries_30d: 87, users_30d: 2 (system.query.history, word-boundary rlike). Common join/filter columns: `claim_id`, `currency_code`, `is_current`, `valued_as_of`

## Declared constraints

none (information_schema.table_constraints returned 0 rows)

## Data quality flags

* (`claim_id`, `currency_code`) is not unique (223 duplicate keys): the grain is the participation, not claim x currency (corrects docs/scope/proposed_scope.md).
* All `recovered_*` measures are 0; all `*_medical` measures are 0.
* Single valuation date 2026-12-20 and `is_current` true on every row: no history.
* Amounts are in the original `currency_code`; summing across currencies without conversion mixes USD, GBP and EUR.

## Materialization signals

`multi_join`; `filter_columns`: `currency_code`, `is_current`.
