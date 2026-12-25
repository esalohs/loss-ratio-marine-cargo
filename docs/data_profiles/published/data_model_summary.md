# Data Model Summary — marine_cargo_loss_ratio (published tables)

Session 28 (wave d7, run 162490894450534). Scope: every table in the published schema crb_we_marine_uat.dev_ethan_lee_marine_cargo_published (the `sdk_config.json` `source_schemas` entry and the `de_sources.json` destination), built by the project pipeline. Not the original sources (docs/data_profiles/*.md) and not the transform schema. The 4 hidden `__materialization_mat_*` backing tables in the schema are pipeline internals of these materialized views and are not profiled. All figures are exact. Machine-readable twin: docs/data_profiles/published/joins.json.

## Tables
| table | rows | grain | primary_key | role | profile |
|---|---|---|---|---|---|
| crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio | 219 | one row per marine cargo policy, valued 2026-12-20 (premium + claims, USD) | policy_id | fact (policy grain; premium carrier) | [policy_loss_ratio](policy_loss_ratio.md) |
| crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials | 447 | one row per claim participation financial position (claim x participation x currency), valued 2026-12-20 | loss_claims_financial_detail_id | fact (claim financial grain) | [claim_financials](claim_financials.md) |
| crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.loss_ratio_by_year_class | 13 | one row per row_type x underwriting_year x class_of_business (class rows, year totals, portfolio total) | row_type, underwriting_year, class_of_business | aggregate (report table) | [loss_ratio_by_year_class](loss_ratio_by_year_class.md) |
| crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.excluded_records | 0 | one row per source_table x record_id x rule (excluded or flagged record) | source_table, record_id, rule (not proven: 0 rows) | exceptions list | [excluded_records](excluded_records.md) |

## Entity-relationship diagram
```mermaid
erDiagram
  POLICY_LOSS_RATIO ||--o{ CLAIM_FINANCIALS : "policy_id = policy_id"
  LOSS_RATIO_BY_YEAR_CLASS ||--o{ POLICY_LOSS_RATIO : "underwriting_year, class_of_business (row_type = class)"
  POLICY_LOSS_RATIO ||--o{ EXCLUDED_RECORDS : "policy_id (not verified, 0 rows)"
```

## Joins
| left | right | keys | verified_cardinality | orphan_rate | query_used |
|---|---|---|---|---|---|
| crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials | crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio | policy_id = policy_id | many_to_one | 0.0 | WITH l AS (SELECT policy_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials GROUP BY policy_id), r AS (SELECT policy_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio GROUP BY policy_id) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |
| crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio | crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.loss_ratio_by_year_class | underwriting_year = underwriting_year, class_of_business = class_of_business | many_to_one | 0.0 | WITH l AS (SELECT struct(underwriting_year, class_of_business) AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio GROUP BY 1), r AS (SELECT struct(underwriting_year, class_of_business) AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.loss_ratio_by_year_class WHERE row_type = 'class' GROUP BY 1) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |

Join measures:
* claim_financials to policy_loss_ratio: max 8 left rows per key, max 1 right row, 209 matched keys; 447 left rows, 0 orphans (pattern D); 10 of 219 policies unreferenced (rate 0.0457, pattern D2: the nil-claim policies, claim_count 0). underwriting_year and class_of_business agree on every joined row (checked).
* policy_loss_ratio to loss_ratio_by_year_class: valid only with the right side filtered to row_type = 'class' (the year_total and portfolio_total rows have null class). max 44 left rows per key, max 1 right row, 6 matched keys; 219 left rows, 0 orphans; 0 of 6 right keys unreferenced. Joining a fact to an aggregate is a check, not a modeling join: synthesis should not join these; it should aggregate policy_loss_ratio in the metric view.

Cross-table reconciliation (exact): paid_usd 25,158,569.99, outstanding_usd 75,400.00, incurred_usd 25,233,969.99 and 223 claims are the same in claim_financials, policy_loss_ratio and each row_type of loss_ratio_by_year_class; earned_premium_usd 135,969,863.01 and 219 policies are the same in policy_loss_ratio and loss_ratio_by_year_class. Per policy, policy_loss_ratio paid, outstanding, incurred and claim_count equal the claim_financials sums (0 differences).

## Materialization candidates
| table_or_join | signals | suggested dimensions | note |
|---|---|---|---|
| claim_financials -> policy_loss_ratio | fan_out | underwriting_year, class_of_business, is_immature, currency_code | Premium is at policy grain; reading premium through claim_financials repeats it per claim row. Base the loss ratio metric view on policy_loss_ratio (premium and claims already at policy grain); use claim_financials only for claim and currency-level measures, with count(DISTINCT claim_id) for claim counts. No table is large (max 447 rows); no materialization needed. |

## Data quality flags
| table | column | issue | impact on metric views |
|---|---|---|---|
| loss_ratio_by_year_class | row_type | Mixed grain: class, year_total and portfolio_total rows each hold the full total | Never aggregate over all rows; filter row_type or do not use it as a metric view source |
| policy_loss_ratio, loss_ratio_by_year_class | loss_ratio | Stored per-row ratio | Measure must be sum(incurred_usd) / sum(earned_premium_usd), never SUM/AVG(loss_ratio) |
| claim_financials | claim_id, currency_code | Not unique (one row per participation) | Claim count = count(DISTINCT claim_id) |
| all | class_of_business | Only `cargo`; no hull and machinery or marine liability rows | The class dimension has one value; questions about other classes return nothing |
| all | recoveries_usd | 0 on every row | Recoveries measure is always 0 today |
| claim_financials | (ace_incurred) | Design lists ace_incurred for claim_financials; the published table has no such column | ace_incurred_usd is available only at policy and report grain |
| excluded_records | all | 0 rows | Exclusions list is empty today; joins from it are not verifiable |
| policy_loss_ratio | is_immature | true for underwriting years 2025 and 2026 | Use as a dimension/filter to separate immature years |

## Not available
* DESCRIBE DETAIL and DESCRIBE HISTORY: EXPECT_TABLE_NOT_VIEW (all 4 tables are materialized views). Size and file counts are not reported; last refresh comes from DESCRIBE TABLE EXTENDED (2026-12-25T16:51Z, refresh schedule MANUAL).
* Declared constraints: none (information_schema.table_constraints has no rows for these tables).
* Joins from excluded_records (policy_id, claim_id): not verifiable on 0 rows; not in the Joins table.
* Usage: 1 query in 30 days per table (tables created today); join/filter extraction skipped.
