# Session 01: Inputs Check — wave d0 (run 909590391155733)

## Summary

All inputs for `loss_ratio_marine_cargo` validated successfully. 15 source tables across 3 schemas (crb_we_di_dev.raw, transform, published) are readable. The single PDF control (`client_incurred_claims`, 43 statements) was parsed by `extract-controls` (SDK 0.1.16) into 220 rows in `crb_we_marine_uat.dev_ethan_lee_marine_cargo_transform._control_client_incurred_claims`. The destination catalog exists and is owned by the build user; both published schemas are creatable. No access problems.

## Prior runs

Session 01 passed in runs 545317039190955 and 38903460339659 on branch `genie-build-development` (earlier branch). This run is on branch `genie-build-development-v4` (new scaffold). The control extraction was re-run because the transform schema did not exist on this branch.

## Checks

| Check | Result |
|---|---|
| Branch is genie-build-development-v4 | pass (HEAD 0326d74, clean) |
| validate_config 0 errors | pass (SDK 0.1.16) |
| 6 SDK skills in skill list | pass |
| 15 source tables expanded and readable | pass (check_access: no problems) |
| Control path readable (43 PDFs) | pass |
| extract-controls exit 0 | pass (43/43 parsed, 220 rows) |
| Control table describable | pass (11 columns) |
| Destination schemas exist or creatable | pass (transform exists; published creatable; semantic creatable) |
| Precedents access | pass (lessons dir readable, empty; Pages domain readable, no Pages) |
| Access problems = none | pass |

## Changes

### Files
* `docs/inputs_report.md` — created

### Assets
* `crb_we_marine_uat.dev_ethan_lee_marine_cargo_transform._control_client_incurred_claims` — 220 rows (by extract-controls)
* `crb_we_marine_uat.dev_ethan_lee_marine_cargo_transform._control_client_incurred_claims_parsed` — raw parse output (by extract-controls)
* Schema `crb_we_marine_uat.dev_ethan_lee_marine_cargo_transform` — created by extract-controls

### Extraction report
* `docs/reconciliation/controls/client_incurred_claims_extraction.md` — written by extract-controls

## Notes

* `de_sources.json` sets `semantic_schema` = `dev_ethan_lee_marine_cargo_published`, while `sdk_config.json` sets `target_schema` = `marine_cargo_published`. The metric view job uses `sdk_config.json`.
* The lessons volume is empty; no precedents available.
* The Pages domain has no Pages yet.
