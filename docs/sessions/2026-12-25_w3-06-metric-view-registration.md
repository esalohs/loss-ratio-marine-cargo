# Session 06 (wave 3): Metric View Registration & Smoke Tests

Run 704719560704888, job 748118729338354, task w3_session, mode edit (allow_deploy, allow_execute), continuation 0, branch genie-build-development-v4 (head c9c7ef15c1d601d9232468a4c498598af397f332), 2026-12-25. Status: pass.

The UC skill `genie_build_session_runner` could not be loaded, so the bundle fallback SKILL.md was followed. No Git commands were run.

## Prerequisites

* Git folder on `genie-build-development-v4` (repos API).
* `ontology-metric-views/.databricks/bundle/dev/variable-overrides.json` present (not opened, printed or edited).
* SDK wheel `releases/0.1.16/genie_ontology_modeled_knowledge_sdk-0.1.16-py3-none-any.whl` exists in `/Volumes/crb_we_wtw_agentic_de_dev/wtw_agentic_de/sdk_wheels` and is readable by the run-as user.

## What was done

1. `bundle validate --strict --target dev` in `ontology-metric-views/`: Validation OK.
2. `bundle deploy --target dev` (owner authorization 2): created `jobs.register_metric_views` (job id 482453547967950, `[dev ethan_lee] register_metric_views`).
3. `bundle run register_metric_views --target dev --no-wait` (authorization 3), then polled: run 280333618209598 TERMINATED SUCCESS, 17:55:38Z to 17:57:35Z (build run started 17:30:39Z).
4. Read every task output: ensure_schema (schema existed, created false, grant to the developer, no warnings), generate_manifest (3 views, 0 warnings), 3 register_single_mv iterations all `registered`, smoke_test 3/3 passed, cardinality_test 1 join checked, 0 failed.
5. Wrote `docs/registration/registration_results.md` and `docs/registration/resolved_target.json` (catalog `crb_we_marine_uat`, schema `dev_ethan_lee_marine_cargo_published`, warehouse 9b2a4bf687b0b607; computed with the SDK's `targets.target_from_summary` from the `bundle summary --target dev` values).
6. Recorded in `docs/resources/created.json`: bundle `ontology-metric-views` (role metric_views, created true), the 3 metric views (created true, with UC table ids), and schema `crb_we_marine_uat.dev_ethan_lee_marine_cargo_published` with created false (it was created 2026-12-25T16:50Z, before this build run, as the pipeline's dev published schema).

## Decisions

* The `wtw-agentic-de record-resource` CLI is not installed in the session's compute, and session files must be written with workspace file tools, not from shell or code. The ledger entries were therefore added with the file edit tool in the exact shape `resources_ledger` documents (identity fields from the UC tables / schemas API), then checked with `resources_ledger.load` (valid, 17 objects, no duplicate keys).
* `resolved_target.json` was written with the file edit tool with the content `targets.target_from_summary` returned, for the same reason (not `targets resolve --out`).

## Checks

| Check | Result | Detail |
|---|---|---|
| bundle validate --strict (ontology-metric-views, dev) | pass | Validation OK |
| bundle deploy (dev) | pass | 1 created, 0 changed, 0 deleted |
| registration_job | pass | run 280333618209598 SUCCESS, started after the build run |
| mv_smoke | pass | 3/3 manifest entries registered; smoke_test and cardinality_test SUCCESS; installed wheel 0.1.16, no vendored copy in the bundle |
| UC cross-check | pass | information_schema lists 3 METRIC_VIEW objects created during the run |
| resolved_target | pass | file has catalog, schema, warehouse_id, source, resolved_at |
| created.json valid | pass | resources_ledger.load OK |

## Resolved targets

* `register_metric_views` job (bundle ontology-metric-views, dev): 482453547967950.

## Requests

None.
