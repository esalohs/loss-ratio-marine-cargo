# Session 28 (wave d7): Profile the published tables

Run: 162490894450534 (job 748118729338354, task wd7_session), continuation 0. Mode: edit, allow_execute. Branch genie-build-development-v4 at c036a79 (checked read-only through the Repos API; no Git commands). Skill: ontology-deep-eda. SDK 0.1.16 wheel installed for the joins.json check (`__version__` 0.1.16).

## Result
Pass. The published schema crb_we_marine_uat.dev_ethan_lee_marine_cargo_published holds 4 materialized views (plus 4 hidden `__materialization_mat_*` backing tables, not profiled). Each has a profile; the data model summary has a join table with verified cardinalities and the queries.

| table | rows | grain / key | role |
|---|---|---|---|
| policy_loss_ratio | 219 | policy_id | fact (policy grain, premium) |
| claim_financials | 447 | loss_claims_financial_detail_id (claim x participation x currency) | fact |
| loss_ratio_by_year_class | 13 | row_type, underwriting_year, class_of_business | aggregate report |
| excluded_records | 0 | source_table, record_id, rule (not proven) | exceptions list |

## Findings for metric view synthesis (session 05)
* Base the loss ratio metric view on policy_loss_ratio: premium and claims are already at policy grain. claim_financials -> policy_loss_ratio on policy_id is many_to_one (max 8, 0 orphans, 10 nil-claim policies unreferenced); reading premium through claim_financials fans out.
* loss_ratio_by_year_class mixes grains (class, year_total, portfolio_total rows each hold the full total). Do not use it as an unfiltered source.
* Loss ratio must be sum(incurred_usd) / sum(earned_premium_usd); the stored loss_ratio column equals that per row.
* Claim count in claim_financials = count(DISTINCT claim_id) ((claim_id, currency_code) repeats: one row per participation).
* Only class `cargo`; recoveries are 0 everywhere; is_immature is true for 2025 and 2026.
* Totals reconcile exactly across the three non-empty tables: earned 135,969,863.01, incurred 25,233,969.99, 219 policies, 223 claims, portfolio loss ratio 0.185585 (matches session 25).
* The design lists `ace_incurred` for claim_financials; the published table has no such column (ace_incurred_usd only in policy_loss_ratio and loss_ratio_by_year_class). Not a session 28 issue; noted for the owner and session 05.

## Checks
| check | result |
|---|---|
| One profile per published table (4) | pass |
| Every join row has verified_cardinality and query_used (2 rows, both many_to_one) | pass |
| Cardinality re-checked by count vs count(DISTINCT key) on each right side | pass |
| joins.json loads with genie_ontology_modeled_knowledge_sdk.joins.load | pass (after fixing 2 role values and right_rows) |
| No sensitive columns (none matched the rules); no row-level sensitive values | pass |
| No pipeline ids or other workspace ids in outputs (only the run id, as in session 04) | pass |
| Read-only SQL only | pass |

Not available: DESCRIBE DETAIL / DESCRIBE HISTORY (EXPECT_TABLE_NOT_VIEW on materialized views; last refresh taken from DESCRIBE TABLE EXTENDED); no declared constraints; usage too sparse for join/filter extraction (tables created today).

## Changes
* docs/data_profiles/published/claim_financials.md, policy_loss_ratio.md, loss_ratio_by_year_class.md, excluded_records.md, data_model_summary.md, joins.json (all new).
* No assets changed.

## Requests
None.
