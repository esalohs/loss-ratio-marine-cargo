# Session 25 (wave d6): Deploy and run the pipeline, fix until stable

Run: 162490894450534 (job 748118729338354, task wd6_session), continuation 0. Mode: converge. Branch genie-build-development-v4 (checked read-only with `git rev-parse`; on branch). No Git writes.

## Result
Pass. Attempt 1 was stable: `bundle deploy --target dev` created the `published_schema` schema and the `de_pipeline` pipeline, and `bundle run de_pipeline --target dev` ran update `918c1a8e-1742-44de-9236-d88d39e36a70` to `COMPLETED` with no ERROR or WARN events. No code fix was needed.

## Resolved targets
* `de_pipeline`: pipeline `c9accbcb-a566-4fe4-918c-c98d98c2b3b5`, name `[dev ethan_lee] loss_ratio_marine_cargo_pipeline`.
* `published_schema`: `crb_we_marine_uat.dev_ethan_lee_marine_cargo_published`.

## Checks
* Event log of the update: 22 expectations report metrics (all design names), 0 failed and 0 dropped records each, the same as the design counts. No budget is set on the runtime target, so none is enforced. Nothing for Gate 2 from expectation counts.
* Tables (read back with `count(*)` and `DESCRIBE TABLE EXTENDED`, all materialized views last refreshed 16:51 UTC by this update): t_fx_rate 3, t_policy 219, t_claim 223, t_claim_financial 447, policy_loss_ratio 219, loss_ratio_by_year_class 13, claim_financials 447; quarantines 0; excluded_records 0. Columns match the design.
* `loss_ratio_by_year_class` equals the design's expected results on every year and the portfolio row (219 policies, earned 135,969,863, incurred 25,233,970, 223 claims, loss ratio 0.1856).
* `bundle validate --strict --target dev`: Validation OK.

## Note for the gate
* `excluded_records` (published) has 0 rows. The design says 0 rows today: it lists quarantined and flagged rows, and every rule passes on all rows. It is treated like a quarantine table here. Filling it would mean inventing failures. The gate's "more than 0 rows" clause should exempt it; if it does not, the owner needs to decide.

## Changes
* `data-pipelines/RUN_NOTES.md` (new): final update, rows per table, expectations next to design counts, attempts.
* `docs/resources/created.json` (new, written by `wtw-agentic-de record-resource`, SDK 0.1.16 wheel): bundle `data-pipelines` (role pipeline, target dev) and 11 tables. `t_fx_rate_check` is private (not in Unity Catalog), so the lookup failed and it is not recorded.
* Assets: pipeline and published schema created by deploy; 11 materialized views written by the update.

## Requests
None.
