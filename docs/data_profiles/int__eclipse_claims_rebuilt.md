# Profile: crb_we_di_dev.transform.int__eclipse_claims_rebuilt

* Rows: 670 | Size: n/a (materialized view: DESCRIBE DETAIL not supported) | Files: n/a | Figures: exact
* Grain: one row per broker claim, currency and interest | Primary key: BrokerClaimNumber, CurrencyCode, interest (verified by pattern C: 0 duplicate keys, 0 null key rows) | Role: fact
* Update cadence: materialized view; DESCRIBE HISTORY not supported (EXPECT_TABLE_NOT_VIEW). Last refresh 2026-12-20 (information_schema.tables.last_altered)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| PolicyNumber | string | 0.0 | 209 | 0.3119 | fk |  |
| PolicyInception | date | 0.0 | 5 | 0.0075 | date |  |
| PolicyExpiration | date | 0.0 | 5 | 0.0075 | date |  |
| BrokerClaimNumber | string | 0.0 | 223 | 0.3328 | key |  |
| ClaimStatus | string | 0.0 | 2 | 0.003 | dimension |  |
| IncidentDate | date | 0.0 | 5 | 0.0075 | date |  |
| ClientName | string | 0.0 | 45 | 0.0672 | dimension | name column (values withheld) |
| LocationName | string | 0.0 | 2 | 0.003 | dimension | name column (values withheld) |
| ClaimDescription | string | 0.0 | 2 | 0.003 | text | sensitive (values withheld) |
| CurrencyCode | string | 0.0 | 3 | 0.0045 | key |  |
| interest | string | 0.0 | 3 | 0.0045 | key |  |
| paid_indemnity | decimal(19,4) | 0.0 | 220 | 0.3284 | measure |  |
| paid_fees | decimal(19,4) | 0.0 | 46 | 0.0687 | measure |  |
| outstanding | decimal(19,4) | 0.0 | 4 | 0.006 | measure |  |

## Value distributions

* `PolicyInception`: min 2021-01-01, max 2025-01-01
* `PolicyExpiration`: min 2021-12-31, max 2025-12-31
* `IncidentDate`: min 2021-02-15, max 2025-02-15
* `paid_indemnity`: min 0.0000, max 20000000.0000, avg 36536.88
* `paid_fees`: min 0.0000, max 10000.0000, avg 178.04
* `outstanding`: min 0.0000, max 49000.0000, avg 104.48

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| BrokerClaimNumber | published.loss_claims.broker_claim_number (claims_rebuilt_to_loss_claims, from left) | 0.0 (orphan) | many_to_one |
| BrokerClaimNumber, CurrencyCode, interest | transform.stg__eclipse_loss.BrokerClaimNumber, CurrencyCode, interest (stg_to_claims_rebuilt, to right) | 0.0 (unreferenced) | many_to_one |

## Coded values

Every non-sensitive column with fewer than 20 distinct short values (this covers the columns named under `## Values from EDA` in docs/semantics/). Meanings: not confirmed unless stated.

* `ClaimStatus`: Closed (664), Open (6) - meaning: not confirmed
* `CurrencyCode`: USD (250), GBP (231), EUR (189) - meaning: not confirmed
* `interest`: expenses (224), cargo (223), general average (223) - meaning: not confirmed

## Lineage

upstream_tables: 1, downstream_tables: 0, entity_types: 3, last_seen: 2026-12-22 (system.access.table_lineage, last 90 days, counts only)

## Usage

queries_30d: 4, users_30d: 1 (system.query.history, word-boundary rlike). Common join/filter columns: skipped (usage sample not diverse: 4 distinct query shapes)

## Declared constraints

none (information_schema.table_constraints returned 0 rows)

## Data quality flags

* Measures do not reproduce from a plain sum of `stg__eclipse_loss` by (`BrokerClaimNumber`, `CurrencyCode`, `interest`): `paid_indemnity` differs on 224 of 670 keys with `IsActive` rows, 445 with all rows. The rebuild rule needs confirming before this table feeds the general average split.

## Materialization signals

none
