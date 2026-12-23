# Session 28 (wave d7): Profile the published tables

Run 221044510330591, mode edit, branch genie-build-development (checked at start). Plan: docs/plans/plans/28_profile_published.md. Skill: ontology-deep-eda.

## Result

All 5 published materialized views profiled with exact figures. 7 joins verified between them. Data model summary with Mermaid ERD and joins table written.

## Published tables profiled

| table | rows | grain | key | role |
|---|---|---|---|---|
| claim_loss | 670 | claim x currency x interest | (claim_id, currency_code, interest) | fact |
| claim_loss_by_client_year_currency | 220 | client x UW year x currency | (client_party_id, underwriting_year, currency_code) | fact (agg) |
| dim_client | 48 | client party | client_party_id | dimension |
| dim_policy | 219 | policy | policy_id | dimension |
| policy_loss_ratio | 219 | policy | policy_id | fact |

All grains verified unique (pattern C, 0 duplicates). All are materialized views — DESCRIBE DETAIL and DESCRIBE HISTORY not supported.

## Joins verified

7 joins, all with 0 orphans from the left side. Unreferenced dimension keys: 10/219 policies have no claims, 5/48 clients have no claims, 4/48 clients have no policies. All cardinalities are many_to_one except policy_loss_ratio ↔ dim_policy (one_to_one). Full query_used recorded in data_model_summary.md.

## Consistency cross-checks

* policy_loss_ratio.incurred_gross_usd sum (25,233,969.99) = claim_loss.incurred_gross_usd sum.
* policy_loss_ratio.claim_count matches count(distinct claim_id) from claim_loss per policy (0 mismatches).
* claim_loss.client_party_id and underwriting_year match dim_policy on every row (0 mismatches).
* claim_loss_by_client_year_currency.client_id = cast(client_party_id as string) on all 220 rows.

## Data quality flags

* `conveyance` is 'unknown' everywhere (no source for this dimension).
* `recoveries` and `recoveries_usd` are 0 everywhere (net = gross today).
* 1 claim has non-zero GA amounts (USD, paid 91,000).
* 2 parties in dim_client share one global_party_id (47 distinct vs 48 rows).
* 2 policies have inception 2026-01-01 (verify real vs test).
* dim_client.client_name marked sensitive (values withheld).

## Sensitive columns

* dim_client.client_name: 48 distinct, avg length 28.1 — `name` token + avg length > 25 → sensitive. Values withheld in profile.

## Lineage and usage

All 5 tables have lineage in system.access.table_lineage (1–4 upstream, 0–3 downstream). Usage is 2–4 queries / 2 users in the last 30 days (new tables, freshly built by the pipeline). Common join/filter column extraction skipped for all tables (2–3 distinct query shapes, threshold is 5).

## Files written

* docs/data_profiles/published/claim_loss.md
* docs/data_profiles/published/claim_loss_by_client_year_currency.md
* docs/data_profiles/published/dim_client.md
* docs/data_profiles/published/dim_policy.md
* docs/data_profiles/published/policy_loss_ratio.md
* docs/data_profiles/published/data_model_summary.md

## Checks

* One profile per published table: pass (5/5).
* Every join row has verified_cardinality and query_used: pass (7/7).
* No row-level values from sensitive columns: pass.
* Read-only SQL only: pass (no CREATE/INSERT/UPDATE, no Git commands).

## Requests

None.
