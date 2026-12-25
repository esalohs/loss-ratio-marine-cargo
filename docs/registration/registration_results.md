# Metric View Registration Results (wave 3, session 06)

Build run 704719560704888 (started 2026-12-25T17:30:39Z), branch genie-build-development-v4 (head c9c7ef15c1d601d9232468a4c498598af397f332). Bundle `ontology-metric-views`, target `dev`.

## register_metric_views job run

| Field | Value |
|---|---|
| Job id | 482453547967950 (`[dev ethan_lee] register_metric_views`, created by this deploy) |
| Run id | 280333618209598 |
| Result state | TERMINATED / SUCCESS |
| Start time | 2026-12-25T17:55:38Z (after the build run started) |
| End time | 2026-12-25T17:57:35Z |
| Started with | `bundle run register_metric_views --target dev` |

## Tasks

| Task | Task run id | Result | Output |
|---|---|---|---|
| ensure_schema | 298084289634760 | SUCCESS | schema already existed (`created: false`); USE SCHEMA + SELECT granted to the deploying developer; no grant warnings |
| generate_manifest | 47262915034421 | SUCCESS | 3 metric views, 0 warnings |
| register_each_mv (for_each, 3 iterations) | 648894915804903 | SUCCESS | 3 of 3 iterations SUCCESS |
| smoke_test | 761682851686494 | SUCCESS | `{"metric_views": 3, "passed": 3, "failed": []}` |
| cardinality_test | 977298659663208 | SUCCESS | `{"metric_views": 3, "checked": 1, "failed": []}` (1 join checked: claim_financials -> policy_loss_ratio; no inflation) |

## Per-view registration (manifest.json: 3 entries)

| Metric view | Subdomain | Iteration run id | Columns | Registered |
|---|---|---|---|---|
| `${target_catalog}.${target_schema}.mv_marine_cargo_loss_ratio_claim_financials` | claims | 104290929118160 | 21 | yes |
| `${target_catalog}.${target_schema}.mv_marine_cargo_loss_ratio_excluded_records` | data_quality_controls | 952126983034706 | 13 | yes |
| `${target_catalog}.${target_schema}.mv_marine_cargo_loss_ratio_policy` | underwriting | 379760032326766 | 23 | yes |

Failing views: none.

Independent check: Unity Catalog `information_schema.tables` for the resolved schema lists all 3 views with `table_type = METRIC_VIEW`, created 2026-12-25T17:56:53Z (during this run).

## SDK imported by the job

Installed wheel `genie_ontology_modeled_knowledge_sdk-0.1.16-py3-none-any.whl` from the SDK `sdk_wheels` volume (`releases/0.1.16`), through the job environment `sdk` (dependency resolved in `bundle summary`). Not vendored: the bundle has no `src/genie_ontology_modeled_knowledge_sdk_vendored/` folder, so the notebooks' `load_sdk()` imports the installed package.

## Resolved target

`docs/registration/resolved_target.json` (catalog, schema, warehouse_id from `bundle summary --target dev`, resolved with `targets.target_from_summary`). The schema is the data-engineering pipeline's dev published schema (`schema_prefix` + `schema_name`).
