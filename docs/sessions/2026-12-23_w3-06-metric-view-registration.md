# Session 06 (wave 3): Metric View Registration & Smoke Tests

Build run 805753520535037, branch `genie-build-development` (commit af44f9b), continuation 0.

## What was done

1. Branch check: Git folder on `genie-build-development` (read-only check).
2. Prerequisites: `ontology-metric-views/.databricks/bundle/dev/variable-overrides.json` present (not read or printed); SDK wheel 0.1.14 present at `releases/0.1.14/` of the SDK `sdk_wheels` volume and readable by the run-as user.
3. `bundle validate --strict --target dev` in `ontology-metric-views/`: Validation OK.
4. `bundle deploy --target dev`: created `jobs.register_metric_views` (job id 295321043614339; source-linked deployment, 0 files uploaded).
5. `bundle run register_metric_views --target dev`: run 151183135709472, TERMINATED SUCCESS (04:26:07 to 04:28:24 UTC).
6. Wrote `docs/registration/registration_results.md` and `docs/registration/resolved_target.json` (from `bundle summary --target dev`).

## Results

* All 3 manifest.json views registered (claims 31 columns, client_statement 8, policy_loss_ratio 30).
* smoke_test: 3/3 passed. cardinality_test: 3/3 checked, 0 failed.
* ensure_schema: schema already existed, no grant warnings.
* SDK: installed wheel 0.1.14 via job environment `sdk`; no vendored copy in the bundle.
* Independent check: `information_schema.tables` shows all 3 as METRIC_VIEW, altered during this run.

## Decisions and notes

* `resolved_target.json` written from the bundle summary values rather than `python -m genie_ontology_modeled_knowledge_sdk.targets resolve` (same shape: catalog, schema, warehouse_id, source, resolved_at).
* The deploy created the job (it did not exist in this bundle's dev state before).

## Files and assets

* Files: `docs/registration/registration_results.md`, `docs/registration/resolved_target.json`.
* Assets: job `[dev ethan_lee] register_metric_views` (295321043614339); 3 metric views in the resolved target schema.

## Requests

None.
