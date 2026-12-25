# data-pipelines: loss_ratio_marine_cargo

Declarative Automation Bundle with one Lakeflow Spark Declarative Pipeline (resource key `de_pipeline`, name `loss_ratio_marine_cargo_pipeline`; `[dev <user>] ` prefix in development mode). It builds every table of `docs/design/pipeline_design.md` (Gate 1 round 2, approved 2026-12-25). Written by session 24 (wave d5); deployed and run by session 25.

## Layout

| Path | Contents |
|---|---|
| `databricks.yml` | Bundle, variables, targets `dev` (development, owns the `published_schema` resource) and `prd` (production, no schema resource) |
| `resources/de_pipeline.pipeline.yml` | The pipeline: serverless, triggered, channel CURRENT, default publishing mode |
| `transformations/transform/` | Valuation date, `t_fx_rate`, `t_policy`, `t_claim`, `t_claim_financial` and their quarantine tables (SQL) |
| `transformations/published/` | `policy_loss_ratio`, `loss_ratio_by_year_class`, `claim_financials`, `excluded_records` (SQL) |

## Variables and values

| Variable | Meaning | Default |
|---|---|---|
| `catalog` | Destination catalog | none (dev placeholder `main`) |
| `transform_schema` | Transform schema, before `schema_prefix`; already exists, never a bundle resource | `marine_cargo_transform` |
| `published_schema` | Published schema, before the development-mode prefix | `marine_cargo_published` |
| `schema_prefix` | Prefix of the transform schema; dev: `dev_<short user name>_` | `""` |
| `source_catalog` | Catalog of the source tables | none (dev placeholder `samples`) |
| `source_raw_schema` | Schema of `pas_policy`, `client_party`, `fx_rates` | `raw` |
| `source_published_schema` | Schema of `claim_policy`, `loss_claims`, `loss_claims_financial_detail` | `published` |

Real values live in the gitignored `.databricks/bundle/<target>/variable-overrides.json` (dev: `catalog`, `source_catalog`, from `docs/plans/de_sources.json`). With them dev resolves to transform schema `dev_<user>_marine_cargo_transform` and published schema `dev_<user>_marine_cargo_published`.

Schemas: the only `schemas` resource is `published_schema` (`catalog_name: ${var.catalog}`, `name: ${var.published_schema}`), under `targets.dev.resources`. Development mode names it `dev_<user>_marine_cargo_published`, and dev passes that name to the pipeline (`configuration.published_schema: ${resources.schemas.published_schema.name}`). `prd` declares no schema: the platform team's published schema must already exist and the pipeline uses `${var.published_schema}` as is. The bundle has no `uat` target; add the same resource under `targets.uat.resources` if one is added.

Pipeline configuration keys used in the SQL: `source_catalog`, `source_raw_schema`, `source_published_schema`, `published_catalog`, `published_schema`. Transform datasets are unqualified (pipeline default catalog and schema); published tables are `${published_catalog}.${published_schema}.<table>`.

## Tables per layer

Transform schema (materialized views unless noted):

| Dataset | Grain / key | Notes |
|---|---|---|
| `valuation_date_v` (temporary view) | one row | `max(valued_as_of)` of the current rows of `loss_claims_financial_detail` |
| `t_fx_rate` | `currency_code` | ECLIPSE, latest `effective_date` on or before the valuation date |
| `t_fx_rate_check` (private MV) | `currency_code` | count check for `fx_one_rate_per_currency` |
| `t_policy` | `policy_id` | written and earned premium in USD, `earned_fraction`, `valuation_date` |
| `t_policy_quarantine` | (`policy_id`, `failed_rule`) | policies a drop rule rejects |
| `t_claim` | `claim_id` | policy link, underwriting year from the policy, `loss_date_in_period` |
| `t_claim_quarantine` | (`claim_id`, `failed_rule`) | claims a drop rule rejects |
| `t_claim_financial` | `loss_claims_financial_detail_id` | native and USD paid, outstanding, recoveries, ACE (memo), incurred |
| `t_claim_financial_quarantine` | (`loss_claims_financial_detail_id`, `failed_rule`) | financial rows a drop rule rejects |

Each transform table has a `<table>_staged` temporary view (all rows, all columns the rules need) and a `<table>_checked` temporary view that carries the expectations; the materialized view selects the designed columns from `_checked`, and the quarantine table is built from `_staged` with the same conditions. So the published schema stays as designed while every rule column is available to the expectations.

Published schema:

| Table | Grain / key |
|---|---|
| `policy_loss_ratio` | `policy_id` (cargo policies, including nil-claim policies) |
| `loss_ratio_by_year_class` | (`row_type`, `underwriting_year`, `class_of_business`), `row_type` in `class`, `year_total`, `portfolio_total` (ROLLUP; ratios recomputed from sums) |
| `claim_financials` | `t_claim_financial` row, native and USD (Gate 2 control reconciliation) |
| `excluded_records` | (`source_table`, `record_id`, `rule`), `action` `excluded` or `flagged`, plain-language `reason` |

## Expectations

A rule passes only when its condition is true: conditions that can be null are wrapped in `coalesce(..., false)`, and the quarantine tables use the same conditions.

| Dataset | Expectation | Action |
|---|---|---|
| `t_fx_rate` | `fx_rate_positive` | fail |
| `t_fx_rate_check` | `fx_one_rate_per_currency` (exactly one source rate per currency on the chosen date) | fail |
| `t_policy_checked` | `policy_id_present`, `valuation_date_present` | fail |
| `t_policy_checked` | `policy_period_valid`, `policy_currency_present`, `policy_fx_rate_found` | drop (to `t_policy_quarantine`) |
| `t_policy_checked` | `policy_claim_link_present`, `earned_premium_positive` | warn |
| `t_claim_checked` | `claim_policy_matched`, `claim_consistent` | drop (to `t_claim_quarantine`) |
| `t_claim_checked` | `claim_loss_date_in_period`, `claim_client_not_broker_office`, `claim_client_found` | warn |
| `t_claim_financial_checked` | `financial_claim_matched`, `financial_is_current`, `financial_consistent`, `financial_currency_present`, `financial_fx_rate_found` | drop (to `t_claim_financial_quarantine`) |
| `t_claim_financial_checked` | `financial_incurred_identity`, `financial_amounts_non_negative`, `financial_valued_at_valuation_date` | warn |

`excluded_records` lists every quarantined row (`excluded`), plus `flagged` rows for `earned_premium_positive`, `claim_loss_date_in_period` and `claim_client_not_broker_office`, and `excluded` rows for `class_of_business_not_cargo` (policies left out of the cargo-only published tables; none today).

## Gate 1 answers and where they are implemented

| Decision | Answer | Implementation |
|---|---|---|
| `source_table_scope` (rounds 1, 2) | 6 tables | the only sources read: `pas_policy`, `claim_policy`, `loss_claims`, `loss_claims_financial_detail`, `client_party`, `fx_rates` |
| `exclusion_rules` | 7 rules excluded, broker-office flagged | drop expectations above; `excluded_records`; `claim_client_not_broker_office` warn |
| `class_of_business_rows` | cargo_only | `CARGO INTERNATIONAL` -> `cargo` in `t_policy`; published tables filter `cargo`; comments of `policy_loss_ratio` and `loss_ratio_by_year_class` say the source holds no hull and machinery or marine liability business |
| `earned_premium_basis` | pro_rata_daily_earned | `t_policy.earned_fraction`, `earned_premium_usd` |
| `valuation_date` | claims_valuation_date | `valuation_date_v`; `t_policy.valuation_date`; `valuation_date_present`, `financial_valued_at_valuation_date` |
| `valuation_date_rule` (round 2) | latest_claims_valuation | `valuation_date_v` recomputes `max(valued_as_of)` of the current rows at every update (no fixed date) |
| `voyage_and_declaration_data` | proceed_without | every policy earned pro rata over its policy period |
| `fx_rate_type` | eclipse | `t_fx_rate` (`rate_type = 'ECLIPSE'`) |
| `ace_treatment` | already_in_totals | `incurred = incurred_total - recovered_total` (= paid + outstanding - recoveries); `ace_incurred` memo only |
| `recoveries_display` | show_zero | `recoveries` / `recoveries_usd` published as recorded |
| `underwriting_year_basis` | policy_inception_year | `year(inception)` in `t_policy`; claims and financials take it from the policy |
| `immature_years` | latest_two_years | `is_immature = underwriting_year >= year(valuation_date) - 1` |
| `loss_date_outside_period` | keep_and_flag | `loss_date_in_period`; `claim_loss_date_in_period` warn; flagged in `excluded_records` |
| `claim_count_basis` | all_claims | `count(DISTINCT claim_id)` of `t_claim`, zero-incurred claims included |
| `global_party_id_fan_out` | accept | clients joined on `party_id` only; `global_party_id` never used |
| `precedent_seed_cargo_demo_currency_conversion` | change | one fixed ECLIPSE rate per currency (`t_fx_rate`), not month-end rates |
| `precedent_seed_cargo_demo_ibnr_excluded` | carry_over | no IBNR measure |
| `precedents_carry_over` | earned_premium_denominator | `loss_ratio = incurred_usd / earned_premium_usd` |
| `precedents_not_applicable` | net_of_reinsurance | gross amounts only, 100% share |

## Change requests

Every `requested` entry of kind `pipeline` in `reviews/decisions.yaml` (Gate 1 and Gate 2, open or resolved):

| id | Gate / round | Change | Status | Implemented in |
|---|---|---|---|---|
| `valuation_date` | Gate 1 (design), round 1 | Earn premium to the claims valuation date carried on the financial rows instead of the run date (target `t_policy`) | resolved in the design (wave d3, round 2, outcome done); implemented here | `transformations/transform/valuation_date.sql` (`valuation_date_v`), `transformations/transform/t_policy.sql` (`earned_fraction` to `least(valuation_date, expiration)`, `valuation_date` column, `valuation_date_present`), `transformations/transform/t_claim_financial.sql` (`financial_valued_at_valuation_date`), `transformations/transform/t_fx_rate.sql` (rate on or before the valuation date) |

No Gate 2 entries exist yet.

## Deploy and run (session 25)

From this folder: `databricks bundle deploy --target dev`, then `databricks bundle run de_pipeline --target dev`. Validate with `databricks bundle validate --strict --target dev`.
