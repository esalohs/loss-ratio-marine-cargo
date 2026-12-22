# Session 01 — Inputs Check (wave d0)

* **Status:** pass
* **SDK:** 0.1.14 (wheel from `/Volumes/crb_we_wtw_agentic_de_dev/ontology_sdk/sdk_wheels/releases/0.1.14/`)
* **Date:** 2026-12-22
* **Run:** 545317039190955

## What was done

1. Installed SDK 0.1.14 wheel and ran `validate_config` on `sdk_config.json` — 0 errors.
2. Expanded DE sources from `de_sources.json` (1 system, 3 schemas) to 15 tables. All readable.
3. Ran `extract-controls` in-process (subprocess auth failed on serverless; ran via `cli.main` with the existing `WorkspaceClient`). 43 PDFs parsed, 220 rows written to `crb_we_marine_uat.dev_ethan_lee_transform_v2._control_client_incurred_claims`. All checks passed. Report at `docs/reconciliation/controls/client_incurred_claims_extraction.md`.
4. Destination: catalog `crb_we_marine_uat` exists (owner). Transform schema `dev_ethan_lee_transform_v2` exists; two non-pipeline tables (`_control_client_incurred_claims`, `_control_client_incurred_claims_parsed`). Published schema `dev_ethan_lee_published_v2` does not exist yet; creatable (catalog owner). Semantic schema = published schema.
5. No supplemental inputs configured.
6. Precedents: lessons dir readable (2 folders), Pages domain readable (2 pages). No extra page domains or shared_domain_id configured.
7. Wrote `docs/inputs_report.md` with all sections.

## Problems

None. Access problems: none.

## Decisions

None.

## Files modified

* `docs/inputs_report.md` — created
* `docs/reconciliation/controls/client_incurred_claims_extraction.md` — created by `extract-controls`

## Assets modified

* `crb_we_marine_uat.dev_ethan_lee_transform_v2._control_client_incurred_claims` — 220 rows written by `extract-controls`

## Checks

| Check | Result |
|---|---|
| validate_config 0 errors | pass |
| 6 SDK skills in skill list | pass |
| 15 source tables expanded, all readable | pass |
| Control path readable, 43 PDFs, extraction pass | pass |
| Destination schemas exist or creatable | pass |
| Access problems = none | pass |

## Requests

None.

## Re-validation (run 38903460339659, already completed)

The d0 gate of run 545317039190955 failed only on the git push (HTTP 403 to origin), not on this session. This run re-validated without changing any owned file or re-running `extract-controls`:

* Branch `genie-build-development` at `a3b90e0`, working tree clean.
* SDK 0.1.14 installed from the released wheel; `validate_config` 0 errors.
* `expand_tables` on the `de_sources.json` sources: the same 15 tables; `check_access` no problems.
* Control path still has 43 PDFs; `_control_client_incurred_claims` has 220 rows, 11 columns. Extraction report present.
* Destination unchanged: transform schema exists (same 2 non-pipeline `_control_` tables), published schema not yet created, catalog owned by the build user (creatable).
* Lessons dir readable (`seed_cargo_demo`, `seed_hull_demo`). Pages domain readability not re-checked (unchanged config).
* `docs/inputs_report.md` still matches; not edited.

Owner action outside this session: fix GitHub push permission for `esalohs/loss-ratio-marine-cargo` so the d0 integrator can push.
