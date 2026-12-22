# Inputs Report — loss_ratio_marine_cargo

## Config

| Field | Value |
|---|---|
| target_catalog | `crb_we_marine_uat` |
| target_schema | `published_v2` |
| domain_name | `marine_cargo_loss_ratio` |
| source_schemas | `crb_we_marine_uat.dev_ethan_lee_published_v2` |
| source_catalog_for_reads | `crb_we_marine_uat` |
| source_schema_for_reads | `dev_ethan_lee_published_v2` |
| warehouse_id | `9b2a4bf687b0b607` |
| max_metric_views_per_agent | 30 |
| pages_domain_id | `domains/2f580409-90c9-411e-a608-cec1651846a2` |
| line_of_business | `marine_cargo` |
| precedents_lessons_dir | `/Volumes/crb_we_wtw_agentic_de_dev/ontology_sdk/lessons/` |
| sdk_distribution | `wheel` |
| SDK version | `0.1.14` |
| validate_config errors | 0 |

DE sources (`docs/plans/de_sources.json`) list one system (Claims and policy sources) with three schemas (`crb_we_di_dev.raw`, `crb_we_di_dev.transform`, `crb_we_di_dev.published`). Destination catalog: `crb_we_marine_uat`, transform schema `dev_ethan_lee_transform_v2`, published schema `dev_ethan_lee_published_v2`, semantic schema `dev_ethan_lee_published_v2` (same as published).

## Source tables

Expanded from `de_sources.json` systems. All 15 tables are readable.

| System | Table | Columns | Type |
|---|---|---|---|
| Claims and policy sources | `crb_we_di_dev.published.claim_policy` | 8 | MATERIALIZED_VIEW |
| Claims and policy sources | `crb_we_di_dev.published.claims_stats_claim_lines` | 18 | MATERIALIZED_VIEW |
| Claims and policy sources | `crb_we_di_dev.published.claims_stats_policy_summary` | 15 | MATERIALIZED_VIEW |
| Claims and policy sources | `crb_we_di_dev.published.contract_check_results` | 6 | MANAGED |
| Claims and policy sources | `crb_we_di_dev.published.loss_claims` | 24 | MATERIALIZED_VIEW |
| Claims and policy sources | `crb_we_di_dev.published.loss_claims_financial_detail` | 28 | MATERIALIZED_VIEW |
| Claims and policy sources | `crb_we_di_dev.published.report_parse_results` | 5 | MANAGED |
| Claims and policy sources | `crb_we_di_dev.published.test_results` | 8 | MANAGED |
| Claims and policy sources | `crb_we_di_dev.raw.client_party` | 4 | MANAGED |
| Claims and policy sources | `crb_we_di_dev.raw.eclipse_loss` | 47 | MANAGED |
| Claims and policy sources | `crb_we_di_dev.raw.fx_rates` | 4 | MANAGED |
| Claims and policy sources | `crb_we_di_dev.raw.pas_policy` | 10 | MANAGED |
| Claims and policy sources | `crb_we_di_dev.transform.int__eclipse_claims_rebuilt` | 14 | MATERIALIZED_VIEW |
| Claims and policy sources | `crb_we_di_dev.transform.int__eclipse_participations_rebuilt` | 10 | MATERIALIZED_VIEW |
| Claims and policy sources | `crb_we_di_dev.transform.stg__eclipse_loss` | 52 | MATERIALIZED_VIEW |

## Controls

| Control | Path | Format | PDFs | Readable | Extraction status | Rows | Table |
|---|---|---|---|---|---|---|---|
| client_incurred_claims | `/Volumes/crb_we_marine_uat/raw/controls/claims/incurred_by_client/pdf/` | pdf | 43 | yes | pass (43/43 parsed, 0 failed) | 220 | `crb_we_marine_uat.dev_ethan_lee_transform_v2._control_client_incurred_claims` |

Extraction report: `docs/reconciliation/controls/client_incurred_claims_extraction.md`.

## Destination

| Item | Status |
|---|---|
| Catalog `crb_we_marine_uat` | exists; owner `ethan.lee@databricks.com` |
| Transform schema `dev_ethan_lee_transform_v2` | exists |
| Published schema `dev_ethan_lee_published_v2` | does not exist; creatable (catalog owner has implicit `CREATE SCHEMA`) |
| Semantic schema `dev_ethan_lee_published_v2` | same as published schema |

**Existing tables in transform schema not made by a pipeline** (possible name collision warning):

* `_control_client_incurred_claims` — written by `extract-controls` this session
* `_control_client_incurred_claims_parsed` — pre-existing; not pipeline-managed

These are `_control_` prefixed tables used for reconciliation; unlikely to collide with pipeline output.

## Supplemental inputs

No `supplemental_volume_dirs` or `dashboard_inputs` configured.

## Precedents access

| Item | Status |
|---|---|
| Lessons dir `/Volumes/crb_we_wtw_agentic_de_dev/ontology_sdk/lessons/` | readable (2 project folders: `seed_cargo_demo`, `seed_hull_demo`) |
| Pages domain `domains/2f580409-90c9-411e-a608-cec1651846a2` (CRB Marine/Cargo) | readable (2 existing pages found, filtered by domain) |
| Extra `precedents_page_domains` | not configured |
| `shared_domain_id` | not configured |

## Access problems

none

## Date

2026-12-22
