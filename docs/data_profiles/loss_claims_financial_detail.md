# Profile: crb_we_di_dev.published.loss_claims_financial_detail

* Rows: 447 | Size: not available (DESCRIBE DETAIL: EXPECT_TABLE_NOT_VIEW, materialized view) | Files: not available | Figures: exact
* Grain: one row per claim participation financial position (claim x currency x party role), valued as of 2026-12-20 | Primary key: `loss_claims_financial_detail_id` (verified by pattern C: 0 duplicate groups; `claim_movement_settlement_id` and `claim_party_role_relationship_id` are also unique) | Role: fact (paid, outstanding, recovered, incurred)
* Update cadence: pipeline materialized view; DESCRIBE HISTORY not available (EXPECT_TABLE_NOT_VIEW). information_schema `last_altered` 2026-12-20 14:44 UTC; `etl_updated_date` has one value (2026-12-20 14:44).
* System: Claims and policy sources. No declared constraints.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| loss_claims_financial_detail_id | bigint | 0.0 | 447 | 1.0 | key | |
| loss_claims_financial_detail_key | string | 0.0 | 447 | 1.0 | key (alternate) | sensitive (values withheld): free-text rule (unique, avg length 33.5) |
| claim_id | bigint | 0.0 | 223 | 0.499 | fk | to loss_claims.claim_id |
| claim_movement_settlement_id | bigint | 0.0 | 447 | 1.0 | key (alternate) | |
| claim_party_role_relationship_id | bigint | 0.0 | 447 | 1.0 | key (alternate) | |
| currency_code | string | 0.0 | 3 | 0.007 | fk | native currency; as-of FX lookup key |
| error_details | string | 0.0 | 1 | 0.002 | text | always empty string |
| consistency_grade | string | 0.0 | 1 | 0.002 | dimension | |
| incurred_claim | decimal(18,2) | 0.0 | 436 | 0.975 | measure | |
| incurred_medical | decimal(18,2) | 0.0 | 1 | 0.002 | measure | always 0 |
| incurred_expense | decimal(18,2) | 0.0 | 81 | 0.181 | measure | allocated claims expense |
| incurred_total | decimal(18,2) | 0.0 | 447 | 1.0 | measure | uniqueness is a property of the synthetic data, not a key |
| paid_claim | decimal(18,2) | 0.0 | 436 | 0.975 | measure | |
| paid_medical | decimal(18,2) | 0.0 | 1 | 0.002 | measure | always 0 |
| paid_expense | decimal(18,2) | 0.0 | 78 | 0.174 | measure | |
| paid_total | decimal(18,2) | 0.0 | 447 | 1.0 | measure | not a key |
| outstanding_claim | decimal(18,2) | 0.0 | 5 | 0.011 | measure | |
| outstanding_medical | decimal(18,2) | 0.0 | 1 | 0.002 | measure | always 0 |
| outstanding_expense | decimal(18,2) | 0.0 | 3 | 0.007 | measure | |
| outstanding_total | decimal(18,2) | 0.0 | 5 | 0.011 | measure | |
| recovered_claim | decimal(18,2) | 0.0 | 1 | 0.002 | measure | always 0 |
| recovered_medical | decimal(18,2) | 0.0 | 1 | 0.002 | measure | always 0 |
| recovered_expense | decimal(18,2) | 0.0 | 1 | 0.002 | measure | always 0 |
| recovered_total | decimal(18,2) | 0.0 | 1 | 0.002 | measure | always 0 |
| is_inconsistent | boolean | 0.0 | 1 | 0.002 | dimension | exclusion flag |
| is_current | boolean | 0.0 | 1 | 0.002 | dimension | current participation flag |
| valued_as_of | date | 0.0 | 1 | 0.002 | date | valuation date; as-of FX date |
| etl_updated_date | timestamp | 0.0 | 1 | 0.002 | date | load timestamp |

## Value distributions
* currency_code: USD 167, GBP 154, EUR 126.
* incurred_claim: min 0.00, max 12000000.00, avg 54916.57. incurred_expense: 0.00..6000.00, avg 271.33. incurred_total: 0.00..12006000.00, avg 55187.91.
* paid_claim: 0.00..12000000.00, avg 54764.45. paid_expense: 0.00..6000.00, avg 266.86. paid_total: 0.00..12006000.00, avg 55031.31.
* outstanding_claim: 0.00 on 443 rows; 4 rows with 7600, 11400, 19600, 29400. outstanding_expense: 0.00 443, 400.00 2, 600.00 2. outstanding_total: 0.00 443; 8000, 12000, 20000, 30000 one row each.
* All medical and recovered columns are 0.00 on all 447 rows.
* valued_as_of: 2026-12-20 on all rows.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| claim_id | crb_we_di_dev.published.loss_claims.claim_id | 0.0 | many_to_one (max 4 rows per claim) |
| currency_code (as of valued_as_of) | crb_we_di_dev.raw.fx_rates (rate_type = 'ECLIPSE', latest effective_date <= valued_as_of, i.e. 2026-11-30) | 0.0 | many_to_one |

## Coded values
* currency_code: `USD` 167, `GBP` 154, `EUR` 126 (ISO currency codes).
* consistency_grade: `High` 447. is_inconsistent: false 447. is_current: true 447. error_details: empty string 447.

## Lineage
upstream_tables 2, downstream_tables 4, entity_types 3, last_seen 2026-12-25.

## Usage
queries_30d 91, users_30d 2 (87 distinct query shapes). Common join columns: claim_id, currency_code, valued_as_of. Common filter columns: is_current.

## Data quality flags
* Recoveries are 0 on every row (salvage and subrogation cannot be shown as non-zero).
* Medical components are 0 on every row.
* Amounts are native currency (3 currencies); totals need FX.
* is_current and is_inconsistent are constant, so those exclusions remove nothing today.

## Materialization signals
* multi_join, fan_out (up to 4 rows per claim; aggregate to claim or policy before joining premium).
* filter_columns: is_current.
