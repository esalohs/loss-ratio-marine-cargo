# Profile: crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials

Session 28 (wave d7, run 162490894450534). Published layer, built by the project pipeline (materialized view).

* Rows: 447 | Size: not available (DESCRIBE DETAIL: EXPECT_TABLE_NOT_VIEW on a materialized view) | Files: not available | Figures: exact
* Grain: one row per claim participation financial position (claim x participation x currency), valued 2026-12-20 | Primary key: loss_claims_financial_detail_id (verified by pattern C: 0 duplicates) | Role: fact
* Not a key: (claim_id, currency_code) and (claim_id, client_party_id, currency_code) both repeat (223 duplicated pairs; the participation that separates them is not a published column). 221 claims have 2 rows, 1 claim has 4 rows (2 currencies), 1 claim has 1 row.
* Update cadence: refreshed by the pipeline update on demand (refresh schedule MANUAL), last refresh 2026-12-25T16:51Z (DESCRIBE TABLE EXTENDED; DESCRIBE HISTORY is not supported on materialized views)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| loss_claims_financial_detail_id | bigint | 0.0 | 447 | 1.0 | key | Stable surrogate for claim + participation + currency |
| claim_id | bigint | 0.0 | 223 | 0.4989 | fk | Claim surrogate; constant policy_id and underwriting_year per claim (checked) |
| policy_id | int | 0.0 | 209 | 0.4676 | fk | References policy_loss_ratio.policy_id |
| client_party_id | bigint | 0.0 | 43 | 0.0962 | fk / dimension | Insured client id (the client id of the incurred-by-client control statements); one client per policy (checked) |
| underwriting_year | int | 0.0 | 5 | 0.0112 | dimension | Same as the policy's underwriting_year on every row (checked) |
| currency_code | string | 0.0 | 3 | 0.0067 | dimension | Native currency of the participation |
| class_of_business | string | 0.0 | 1 | 0.0022 | dimension | Only `cargo` |
| claim_status_code | string | 0.0 | 2 | 0.0045 | dimension | Latest Open/Closed status |
| paid | decimal(18,2) | 0.0 | 447 | 1.0 | measure | Paid, native currency |
| outstanding | decimal(18,2) | 0.0 | 5 | 0.0112 | measure | Outstanding, native currency |
| recoveries | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | Recovered, native currency (0 on every row) |
| incurred | decimal(19,2) | 0.0 | 447 | 1.0 | measure | Incurred, native currency (= paid + outstanding - recoveries on every row) |
| paid_usd | decimal(38,6) | 0.0 | 447 | 1.0 | measure | Paid, USD |
| outstanding_usd | decimal(38,6) | 0.0 | 5 | 0.0112 | measure | Outstanding, USD |
| recoveries_usd | decimal(38,6) | 0.0 | 1 | 0.0022 | measure | Recovered, USD (0 on every row) |
| incurred_usd | decimal(38,6) | 0.0 | 447 | 1.0 | measure | Incurred, USD (= paid_usd + outstanding_usd within 0.01 on every row) |
| valued_as_of | date | 0.0 | 1 | 0.0022 | date | Valuation date of the rebuild |

No column is sensitive under the deep EDA rules.

## Value distributions
* underwriting_year: 2025 (92), 2024 (91), 2023 (90), 2021 (88), 2022 (86). No 2026 rows (the 2 policies of 2026 have no claims).
* currency_code: USD (167), GBP (154), EUR (126).
* class_of_business: cargo (447).
* claim_status_code: Closed (443), Open (4).
* valued_as_of: 2026-12-20 (447).
* paid: min 0.00, max 12,006,000.00, avg 55,031.31. paid_usd: min 0, max 12,006,000, avg 56,283.15.
* outstanding: 0.00 on 443 rows; 8,000, 12,000, 20,000, 30,000 on 1 row each. outstanding_usd: 0 on 443 rows; 10,160, 15,240, 20,000, 30,000 on 1 row each.
* recoveries, recoveries_usd: 0 on every row.
* incurred: min 0.00, max 12,006,000.00, avg 55,187.91. incurred_usd: min 0, max 12,006,000, avg 56,451.83.
* Totals: paid_usd 25,158,569.99; outstanding_usd 75,400.00; incurred_usd 25,233,969.99; 223 distinct claims. These equal the policy_loss_ratio and loss_ratio_by_year_class totals.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| policy_id | policy_loss_ratio.policy_id | 0.0 | many_to_one (max 8 rows per policy) |
| excluded_records (claim_id) | excluded_records.claim_id | not measurable (excluded_records has 0 rows) | not verified |

Unreferenced right keys: 10 of 219 policies have no claim_financials row (the nil-claim policies; claim_count 0 in policy_loss_ratio).

## Coded values
* class_of_business: `cargo` (447). meaning: marine cargo (table comment: "Marine cargo only").
* claim_status_code: `Closed` (443), `Open` (4). meaning: latest claim status (column comment). Note: raw.eclipse_loss.ClaimStatus counts (4487 / 66) are on the raw claim movement grain, not this grain.
* currency_code: `USD` (167), `GBP` (154), `EUR` (126). meaning: ISO currency of the participation.
* Participation type (term participation.md: UW, Consortium, Pool) is not published in this table.

## Lineage
upstream_tables 2, downstream_tables 0, entity types 1, last_seen 2026-12-25 16:51 UTC (system.access.table_lineage, 90 days).

## Usage
queries_30d 1, users_30d 1. Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shape). The table was created today.

## Data quality flags
* (claim_id, currency_code) is not unique: a claim has one row per participation. Count claims with count(DISTINCT claim_id), never count(*).
* recoveries and recoveries_usd are 0 on every row.
* Outstanding is non-zero on 4 rows only, and those are exactly the 4 Open rows (checked).
* The design lists an `ace_incurred` (incurred expense) column for claim_financials; it is not in the published table. ace_incurred_usd exists only in policy_loss_ratio and loss_ratio_by_year_class.

## Materialization signals
fan_out: joining policy_loss_ratio (premium) to this table repeats premium per claim row. Aggregate to policy_id first or read premium from policy_loss_ratio only. Not large (447 rows).
