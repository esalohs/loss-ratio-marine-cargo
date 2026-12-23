# Session 24 (wave d5): pipeline authoring

Run 221044510330591, mode edit, branch genie-build-development. Plan: docs/plans/plans/24_pipeline_authoring.md. Nothing was deployed or run.

## Problems

* `data-pipelines/` did not exist: the design (docs/design/pipeline_design.md) and the Gate 1 answers had no pipeline code.
* The published schema `crb_we_marine_uat.dev_ethan_lee_published_v2` does not exist yet (UC read returned 404); the transform schema `dev_ethan_lee_transform_v2` exists (it holds the control tables).
* The first `bundle validate --strict` failed: `parameters` on the pipeline resource must be a map, not a list, and the `transformations` folder did not exist yet.

## Root causes

* First authoring session for the pipeline bundle.
* No earlier wave creates the published schema; pipelines cannot create schemas.
* The pipeline `parameters` field in the bundle schema is a key/value map.

## Changes

* New bundle `data-pipelines/` (name `loss_ratio_marine_cargo-data-pipelines`): variables `catalog`, `transform_schema`, `published_schema`, `source_catalog`, `valuation_date`, `fx_rate_type`, `fx_max_age_days`; targets `dev` (mode development, default) and `prd` (mode production, no values).
* Pipeline resource `de_pipeline`, name `loss_ratio_marine_cargo_pipeline` (resolves to `[dev ethan_lee] loss_ratio_marine_cargo_pipeline`), serverless, triggered, catalog and default schema from variables, glob library `transformations/**`, pipeline parameters for every catalog, schema and business value.
* Schema resource `published_schema` (`published_v2`, resolves to `dev_ethan_lee_published_v2` in dev).
* SQL, one file per table: transform `t_claim`, `t_claim_financials`, `t_claim_interest`, `t_policy`, `t_fx_rate`, `t_client`, each with `<table>_quarantine` (`_failed_expectations`, `_ingested_at`); published `claim_loss`, `policy_loss_ratio`, `claim_loss_by_client_year_currency`, `dim_client`, `dim_policy`. All 20 design expectations with the design's actions.
* `data-pipelines/README.md`: layout, variables, tables per layer, expectations, how each of the 21 Gate 1 decisions is implemented, `## Change requests` (none).

## Decisions

* SQL with pipeline parameters (`:name` through `IDENTIFIER()`), every dataset fully qualified (`catalog.transform_schema.*` / `catalog.published_schema.*`); default publishing mode.
* Each transform table is fed by a temporary view `<table>_candidates`; drop and warn rules sit on the table, the quarantine table re-evaluates the drop rules on the same view. The fail rules (`claim_key_unique`, `party_key_unique`) sit on the candidate view so a duplicate stops the update before the table is written.
* Dataset-level rules `ties_to_financials` and `rate_fresh` sit on private check materialized views (warn).
* "Found" rules use the matched key: `t_claim.client_party_id` is `client_party.party_id` from the join, `claim_exists` uses the `t_claim` side of the join; quarantine rows keep the source claim id.
* `t_policy.client_party_id`: the claim client when the policy's claims have exactly one client, else the single non-broker party whose name equals `insured_name`; `client_attribution` records which.
* `claim_loss.recoveries`: `t_claim_financials.recovered_total` per claim x currency spread over the interest rows in proportion to incurred (equal split when incurred is 0). Recoveries are 0 in the data today, so this changes no number now.
* The published schema is a bundle resource (development mode prefixes it); the transform schema is used as is and must exist.
* Dev schema names derive from `${workspace.current_user.short_name}`, so no user name is written in the bundle.
* No dataset on `stg__eclipse_loss` (lineage only, Gate 1 `staging_claim_filter`).

## Files

* data-pipelines/databricks.yml
* data-pipelines/resources/de_pipeline.pipeline.yml
* data-pipelines/resources/published.schema.yml
* data-pipelines/transformations/transform/t_claim.sql
* data-pipelines/transformations/transform/t_claim_financials.sql
* data-pipelines/transformations/transform/t_claim_interest.sql
* data-pipelines/transformations/transform/t_policy.sql
* data-pipelines/transformations/transform/t_fx_rate.sql
* data-pipelines/transformations/transform/t_client.sql
* data-pipelines/transformations/published/claim_loss.sql
* data-pipelines/transformations/published/policy_loss_ratio.sql
* data-pipelines/transformations/published/claim_loss_by_client_year_currency.sql
* data-pipelines/transformations/published/dim_client.sql
* data-pipelines/transformations/published/dim_policy.sql
* data-pipelines/README.md

## Checks

* `bundle validate --strict --target dev` in data-pipelines/: pass ("Validation OK!"). The resolved JSON shows pipeline name `[dev ethan_lee] loss_ratio_marine_cargo_pipeline`, catalog `crb_we_marine_uat`, schema `dev_ethan_lee_transform_v2`, serverless, not continuous, published schema `dev_ethan_lee_published_v2`.
* pipeline_requests_named: pass. reviews/decisions.yaml read in full: 21 entries, all `status: current`, none `requested`; README `## Change requests` says so.
* Not run (outside this session's scope: no deploy, no pipeline run): a pipeline dry run, so the SQL has not been analysed by the pipeline engine yet. Session 25 deploys and runs it.

## Requests

* To session 25 (converge): the first deploy creates schema `dev_ethan_lee_published_v2`; if it already exists by then, deploy fails on the schema resource and the schema must be bound or the resource removed. Run a dry run first: this session could not execute the SQL.
* To the owner (low): confirm the recoveries spread over interest rows (proportional to incurred) before recoveries appear in the data.
