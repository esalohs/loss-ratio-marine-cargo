# Session 24 (wave d5): Author the transform and published pipeline

Run: 162490894450534 (job 748118729338354, task wd5_session), continuation 0. Mode: edit. Branch genie-build-development-v4 (checked read-only with `git rev-parse`; on branch). No Git writes, no deploy, no pipeline run.

## Result
Pass. `data-pipelines/` is a Declarative Automation Bundle with one Lakeflow Spark Declarative Pipeline (`de_pipeline`, name `loss_ratio_marine_cargo_pipeline`) in SQL. It defines every table of `docs/design/pipeline_design.md` and every expectation the design names, with the designed action. `bundle validate --strict --target dev` passes.

## What was built
* `databricks.yml`: variables `catalog`, `transform_schema`, `published_schema`, `schema_prefix`, `source_catalog`, `source_raw_schema`, `source_published_schema`. Targets `dev` (development, default) and `prd` (production, shared root). The only `schemas` resource is `published_schema` under `targets.dev.resources`. Development mode names it `dev_ethan_lee_marine_cargo_published` (confirmed in `bundle validate --output json`), and dev passes that name to the pipeline configuration. No `uat` target exists, so nothing goes under uat.
* `resources/de_pipeline.pipeline.yml`: serverless, triggered, CURRENT channel. Catalog `${var.catalog}`, schema `${var.schema_prefix}${var.transform_schema}`, which resolves to `dev_ethan_lee_marine_cargo_transform` (existing). Library glob `transformations/**`.
* `transformations/transform/`: `valuation_date_v`, `t_fx_rate` (+ private `t_fx_rate_check`), `t_policy`, `t_claim`, `t_claim_financial`, each with a `_quarantine` MV (failed rule name in `failed_rule`).
* `transformations/published/`: `policy_loss_ratio`, `loss_ratio_by_year_class`, `claim_financials`, `excluded_records` (fully qualified `${published_catalog}.${published_schema}.<table>`).
* `README.md`: layer tables, expectations, each Gate 1 answer and where it is implemented, and `## Change requests`.
* `.databricks/bundle/dev/variable-overrides.json` (gitignored): `catalog` = crb_we_marine_uat, `source_catalog` = crb_we_di_dev (from `docs/plans/de_sources.json`). Session 25 needs it to deploy. `.databricks/.gitignore` was written by the CLI during validate.

## Decisions
* Expectations sit on `<table>_checked` temporary views. Each materialized view then selects only the designed columns, and the quarantine MVs are built from `<table>_staged` with the same conditions. This keeps the published schemas as designed. Session 25 should confirm the expectation metrics show in the event log for these views.
* A rule passes only when its condition is true: conditions that can be null are wrapped in `coalesce(..., false)`.
* `fx_one_rate_per_currency` is a private MV count check. It requires exactly one source ECLIPSE rate per currency on the chosen date, so the QUALIFY cannot silently pick a tied rate.
* `t_claim` joins `t_policy` on `claim_policy_id` (which comes from `claim_policy`) instead of joining `claim_policy` again. The result is the same.
* Added `class_of_business_not_cargo` (`excluded`) to `excluded_records` for policies left out of the cargo-only published tables (0 today). This is recorded as an assumption.
* No real catalog values are in committed YAML. Dev placeholders follow the metric-views bundle.

## Change requests (pipeline kind)
* `valuation_date` (Gate 1 round 1, status requested, resolution done in d3): implemented in `valuation_date.sql`, `t_policy.sql`, `t_claim_financial.sql` and `t_fx_rate.sql`, and named in the README. It is the only ledger entry with `change.kind: pipeline`. There are no Gate 2 entries. The `wtw-agentic-de open-requests` CLI was not run (SDK not installed in this session). The list was read from `reviews/decisions.yaml` directly.

## Checks
* `databricks bundle validate --strict --target dev` (in data-pipelines/): Validation OK.
* Local simulation (read-only): every SQL file was parsed from disk, the configuration substituted, each dataset created as a session temp view with drop rules applied. Results:
  * Row counts: 219 policies, 223 claims and 447 financial rows. All expectations fail on 0 rows, all quarantines and `excluded_records` are empty, and `loss_ratio_by_year_class` has 13 rows.
  * Year and portfolio totals equal the design's expected results table (for example, portfolio: 219 policies, earned 135,969,863, incurred 25,233,970, 223 claims, loss ratio 0.1856; 2026 earned 969,863). `is_immature` is true for 2025-2026.
  * Control reproduction from `claim_financials`: 220/220 keys matched with no extra keys, 220 within tolerance, incurred 24,668,994 on both sides.
  * `policy_loss_ratio` has 219 distinct policies, 10 of them with no claims.
* Coverage: all 22 design expectation names appear as `CONSTRAINT` clauses. Every ledger decision id is named in the README.
* Not run: prd validate (prd needs real `catalog`/`source_catalog` values), dry run (requires a deploy; session 25).

## Files modified
* data-pipelines/databricks.yml, data-pipelines/README.md, data-pipelines/resources/de_pipeline.pipeline.yml
* data-pipelines/transformations/transform/{valuation_date,t_fx_rate,t_policy,t_claim,t_claim_financial}.sql
* data-pipelines/transformations/published/{policy_loss_ratio,loss_ratio_by_year_class,claim_financials,excluded_records}.sql
* data-pipelines/.databricks/bundle/dev/variable-overrides.json (gitignored)

## Requests
None.
