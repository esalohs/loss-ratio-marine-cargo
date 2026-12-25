# Inputs Report — loss_ratio_marine_cargo

## Config

| Field | Value |
|---|---|
| target_catalog | crb_we_marine_uat |
| target_schema | marine_cargo_published |
| domain_name | marine_cargo_loss_ratio |
| source_schemas | crb_we_marine_uat.dev_ethan_lee_marine_cargo_published |
| warehouse_id | 9b2a4bf687b0b607 |
| max_metric_views_per_agent | 30 |
| pages_domain_id | domains/2f580409-90c9-411e-a608-cec1651846a2 |
| precedents_lessons_dir | /Volumes/crb_we_wtw_agentic_de_dev/wtw_agentic_de/lessons/ |
| sdk_distribution | wheel |
| SDK version | 0.1.16 |
| validate_config errors | 0 |

## Source tables

System: **Claims and policy sources** (schemas: crb_we_di_dev.raw, crb_we_di_dev.transform, crb_we_di_dev.published)

| # | Table | Columns | Type |
|---|---|---|---|
| 1 | crb_we_di_dev.published.claim_policy | 8 | MATERIALIZED_VIEW |
| 2 | crb_we_di_dev.published.claims_stats_claim_lines | 18 | MATERIALIZED_VIEW |
| 3 | crb_we_di_dev.published.claims_stats_policy_summary | 15 | MATERIALIZED_VIEW |
| 4 | crb_we_di_dev.published.contract_check_results | 6 | MANAGED |
| 5 | crb_we_di_dev.published.loss_claims | 24 | MATERIALIZED_VIEW |
| 6 | crb_we_di_dev.published.loss_claims_financial_detail | 28 | MATERIALIZED_VIEW |
| 7 | crb_we_di_dev.published.report_parse_results | 5 | MANAGED |
| 8 | crb_we_di_dev.published.test_results | 8 | MANAGED |
| 9 | crb_we_di_dev.raw.client_party | 4 | MANAGED |
| 10 | crb_we_di_dev.raw.eclipse_loss | 47 | MANAGED |
| 11 | crb_we_di_dev.raw.fx_rates | 4 | MANAGED |
| 12 | crb_we_di_dev.raw.pas_policy | 10 | MANAGED |
| 13 | crb_we_di_dev.transform.int__eclipse_claims_rebuilt | 14 | MATERIALIZED_VIEW |
| 14 | crb_we_di_dev.transform.int__eclipse_participations_rebuilt | 10 | MATERIALIZED_VIEW |
| 15 | crb_we_di_dev.transform.stg__eclipse_loss | 52 | MATERIALIZED_VIEW |

All 15 tables readable; `check_access` returned no problems.

## Controls

| Control | Path | Format | Readable | Origin | Table | Rows |
|---|---|---|---|---|---|---|
| client_incurred_claims | /Volumes/crb_we_marine_uat/raw/controls/claims/incurred_by_client/pdf/ | table | yes | pdf | crb_we_marine_uat.dev_ethan_lee_marine_cargo_transform._control_client_incurred_claims | 220 |

* 43 PDF statements in the control path; all parsed successfully by `extract-controls` (exit 0).
* Extraction report: `docs/reconciliation/controls/client_incurred_claims_extraction.md`.
* Control table columns: client_id, underwriting_year, currency_code, incurred, paid, outstanding, source_file, sha256, page, table_index, row_index.
* A second table `_control_client_incurred_claims_parsed` (raw parse output) also created.

## Destination

| Item | Name | Status |
|---|---|---|
| Catalog | crb_we_marine_uat | exists (owner: ethan.lee@databricks.com) |
| Transform schema | crb_we_marine_uat.dev_ethan_lee_marine_cargo_transform | exists (created by extract-controls this run) |
| Published schema | crb_we_marine_uat.dev_ethan_lee_marine_cargo_published | creatable (catalog owner has CREATE SCHEMA) |
| Semantic schema (target_schema) | crb_we_marine_uat.marine_cargo_published | creatable (catalog owner has CREATE SCHEMA) |

Transform schema existing tables (not from a pipeline):
* `_control_client_incurred_claims` — created by extract-controls
* `_control_client_incurred_claims_parsed` — created by extract-controls

Note: `de_sources.json` sets `semantic_schema` = `dev_ethan_lee_marine_cargo_published`, while `sdk_config.json` sets `target_schema` = `marine_cargo_published`. The semantic layer (metric views) will use `marine_cargo_published` per `sdk_config.json`.

## Supplemental inputs

No `supplemental_volume_dirs` or `dashboard_inputs` configured in `sdk_config.json`.

## Precedents access

| Resource | Status |
|---|---|
| Lessons dir `/Volumes/crb_we_wtw_agentic_de_dev/wtw_agentic_de/lessons/` | readable (empty) |
| Pages domain `domains/2f580409-90c9-411e-a608-cec1651846a2` | readable (no Pages in domain yet) |
| precedents_page_domains | not configured |

## Access problems

none

## Date

2026-12-25
