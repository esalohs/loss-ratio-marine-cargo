# Session 25 (wave d6): pipeline converge

Run 221044510330591, mode converge, branch genie-build-development (checked before each deploy). Plan: docs/plans/plans/25_pipeline_converge.md. Runtime target `de_pipeline`.

## Result

Stable after 2 attempts. Final update `603c2cdf-3d18-4f73-a80c-bf389742d660` COMPLETED with no error or warning events. Every designed table exists in its schema with rows (quarantine tables empty, as allowed). Details in data-pipelines/RUN_NOTES.md.

## Resolved targets

* `de_pipeline`: pipeline id `7a224609-2a92-4f26-9501-038b9ccfdb59`, name `[dev ethan_lee] loss_ratio_marine_cargo_pipeline` (from `bundle summary`).
* Schema `crb_we_marine_uat.dev_ethan_lee_published_v2`: created by the first deploy (it did not exist, so no bind was needed).

## Problems and root causes

* Attempt 1 (update `01b0d12f-04f0-402c-afab-14d9cc2bb48b`) failed at analysis with `TABLE_OR_VIEW_NOT_FOUND` on `t_claim` (from `t_policy_candidates`) and `t_claim_interest` (from `t_claim_interest_ties_check` and `claim_loss`). Root cause: a pipeline dataset read through `IDENTIFIER(:catalog || ...)` inside a CTE is resolved against the catalog, not the pipeline graph; the same read in a top-level `FROM`/`JOIN` resolves (t_claim_financials, claim_loss_by_client_year_currency, dim_* had no error).

## Changes

* Moved every CTE read of a pipeline dataset into a top-level temporary view, logic unchanged: `t_policy_claim_client` (t_policy.sql), `t_claim_interest_ties_interest` and `t_claim_interest_ties_financials` (t_claim_interest.sql), `claim_loss_recoveries`, `claim_loss_interest`, `claim_loss_base` (claim_loss.sql), `policy_loss_ratio_claims` (policy_loss_ratio.sql). `GROUP BY ALL` in those reads became explicit group keys.
* New data-pipelines/RUN_NOTES.md (final update, rows per table, expectation metrics vs design, attempts).

## Checks

* Latest update of this run COMPLETED: pass.
* Rows per designed table > 0 (quarantine excepted): pass. t_claim 223, t_claim_financials 447, t_claim_interest 670, t_policy 219, t_fx_rate 30,312, t_client 48, claim_loss 670, policy_loss_ratio 219, claim_loss_by_client_year_currency 220, dim_client 48, dim_policy 219; all 6 quarantine tables 0.
* Expectations: all 20 design rules reported, 0 failed and 0 dropped records, equal to the design counts. No budget is set; no expectation was changed.
* Cross-check against the design (different query than the pipeline): control-grain table has 220 keys and incurred 24,668,994 (design control total); loss ratio by underwriting year 2021 0.4634, 2022 0.0350, 2023 0.0470, 2024 0.0653, 2025 0.0378, the same as the design test; no missing FX rate.
* `bundle validate --strict --target dev`: pass (Validation OK).
* Self-soak: not applicable (triggered pipeline, `soak_minutes` 0).

## Requests

* None blocking. For session 26 (reconciliation): `claim_loss_by_client_year_currency` is built and its incurred total matches the control total; expectation counts give nothing new for Gate 2.
* For session 24 or later pipeline edits (normal): keep `IDENTIFIER()` reads of pipeline datasets in a top-level `FROM`/`JOIN`, never inside a CTE.
