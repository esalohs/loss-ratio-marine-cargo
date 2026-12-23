# Metric view registration results

Session 06, wave 3, build run 805753520535037 (build run started 2026-12-23 03:57:06 UTC).

## Job run

| Field | Value |
|---|---|
| Job | `[dev ethan_lee] register_metric_views` (bundle `loss_ratio_marine_cargo-ontology-metric-views`, target `dev`), job id 295321043614339 |
| Run id | 151183135709472 |
| Result state | TERMINATED SUCCESS |
| Start time | 2026-12-23 04:26:07 UTC (after the build run started) |
| End time | 2026-12-23 04:28:24 UTC |
| Started by | `bundle run register_metric_views --target dev` |

## Tasks

| Task | Result | Output |
|---|---|---|
| `ensure_schema` | SUCCESS | schema existed (`created: false`), granted USE SCHEMA + SELECT to the deploying developer, no grant warnings |
| `generate_manifest` | SUCCESS | 3 metric views, 0 warnings (MV001-MV007 validation passed) |
| `register_each_mv` (for_each, 3 iterations) | SUCCESS | 3 of 3 iterations SUCCESS |
| `smoke_test` | SUCCESS | 3 views, 3 passed, 0 failed |
| `cardinality_test` | SUCCESS | 3 views checked, 0 failed (no join inflation) |

## Per view (every manifest.json entry)

| manifest.json name | Fully qualified name | Registered | Columns | Smoke | Cardinality |
|---|---|---|---|---|---|
| `mv_marine_cargo_loss_ratio_claims` | `${target_catalog}.${target_schema}.mv_marine_cargo_loss_ratio_claims` | yes | 31 | pass | pass |
| `mv_marine_cargo_loss_ratio_client_statement` | `${target_catalog}.${target_schema}.mv_marine_cargo_loss_ratio_client_statement` | yes | 8 | pass | pass |
| `mv_marine_cargo_loss_ratio_policy_loss_ratio` | `${target_catalog}.${target_schema}.mv_marine_cargo_loss_ratio_policy_loss_ratio` | yes | 30 | pass | pass |

Independent check: `information_schema.tables` for the resolved target schema lists all three as `METRIC_VIEW`, last altered 2026-12-23 04:27:36 UTC (during this run).

## SDK imported by the job

Installed SDK wheel `genie_ontology_modeled_knowledge_sdk` 0.1.14 (`releases/0.1.14/genie_ontology_modeled_knowledge_sdk-0.1.14-py3-none-any.whl` in the SDK `sdk_wheels` volume), installed through the job environment `sdk`. Not vendored: the bundle has no `src/genie_ontology_modeled_knowledge_sdk_vendored/` folder, so each notebook's `load_sdk()` imported the installed package.

## Resolved target

`docs/registration/resolved_target.json` holds the dev target's catalog, schema and warehouse_id, taken from `bundle summary --target dev` after deploy.

## Gate 3 rework re-registration (session 30, wave r2, build run 860954589205547)

Build run started 2026-12-23 15:21:05 UTC. Changed views (session 29): `mv_marine_cargo_loss_ratio_policy_loss_ratio` (Clients Without Claims measure, Has Claims / Is Broker Office / view comments) and `mv_marine_cargo_loss_ratio_claims` (FX Rate to USD dimension).

| Field | Value |
|---|---|
| `bundle validate --strict --target dev` | Validation OK |
| `bundle deploy --target dev` | source-linked, 0 files uploaded, 1 resource unchanged |
| Run id | 556241789739483 (job 295321043614339), `bundle run register_metric_views --target dev` |
| Result state | TERMINATED SUCCESS (15:50:54 to 15:53:30 UTC, after the build run started) |
| `generate_manifest` | 3 metric views, 0 warnings |
| `ensure_schema` | schema existed, no grant warnings |
| `smoke_test` | 3 passed, 0 failed |
| `cardinality_test` | 3 checked, 0 failed |

Independent check: `information_schema.tables` last altered 15:52:23 UTC for all three views; columns now claims 32, client_statement 8, policy_loss_ratio 31. `FX Rate to USD` (claims) and `Clients Without Claims` (policy_loss_ratio) resolve; `MEASURE(Clients Without Claims)` = 1, FX Rate to USD values 1.00 / 1.09 / 1.27, as session 29 expected.
