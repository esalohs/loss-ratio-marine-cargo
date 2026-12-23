# loss_ratio_marine_cargo data pipeline

A Declarative Automation Bundle with one Lakeflow Spark Declarative Pipeline (resource key `de_pipeline`, name `loss_ratio_marine_cargo_pipeline`; `[dev <short user name>] loss_ratio_marine_cargo_pipeline` in the `dev` target). It builds the transform tables (cleaned and matched source data with data quality expectations and quarantine tables) and the published tables that the semantic layer reads. It implements `docs/design/pipeline_design.md` and the Gate 1 answers in `reviews/decisions.yaml`.

* Serverless, triggered (`continuous: false`), SQL only, one file per table under `transformations/`.
* Every source is a Delta table (materialized views or managed tables) read in batch by materialized views. No Auto Loader, no streaming.
* Valuation date `2026-12-20` (parameter `valuation_date`).

## Layout

| Path | Content |
| --- | --- |
| `databricks.yml` | Bundle, variables, targets `dev` (development mode) and `prd` |
| `resources/de_pipeline.pipeline.yml` | The pipeline: catalog, default schema, libraries, parameters |
| `resources/published.schema.yml` | The published schema (created by the bundle) |
| `transformations/transform/*.sql` | Transform tables, quarantine tables and checks |
| `transformations/published/*.sql` | Published tables |

## Variables and parameters

Catalog and schema names are bundle variables and reach the SQL as pipeline parameters (`:name`, used through `IDENTIFIER()`), so nothing is hard-coded in the SQL and each target uses its own values.

| Variable | Pipeline parameter | dev value | Meaning |
| --- | --- | --- | --- |
| `catalog` | `catalog` | `crb_we_marine_uat` | Destination catalog |
| `transform_schema` | `transform_schema` | `dev_<short user name>_transform_v2` | Transform schema (exact name; must exist, it holds the reconciliation control tables) and the pipeline's default schema |
| `published_schema` | `published_schema` | `published_v2`, deployed as `dev_<short user name>_published_v2` | Published schema; the bundle creates it and development mode prefixes it |
| `source_catalog` | `source_catalog` | `crb_we_di_dev` | Source catalog (schemas `raw`, `transform`, `published`) |
| `valuation_date` | `valuation_date` | `2026-12-20` | Valuation date of the balances and of the USD conversion |
| `fx_rate_type` | `fx_rate_type` | `ECLIPSE` (default) | FX rate type used for USD |
| `fx_max_age_days` | `fx_max_age_days` | `31` (default) | Largest allowed age of the as-of FX rate (check `rate_fresh`) |

The `prd` target has no values: set `catalog`, `transform_schema`, `published_schema`, `source_catalog` and `valuation_date` there (or with `--var`) before deploying it.

## Commands

Run from this folder. The build deploys and runs the pipeline in its own wave; do not deploy from an authoring session.

* `databricks bundle validate --strict --target dev`
* `databricks bundle deploy --target dev`
* `databricks bundle run de_pipeline --target dev`

## Tables

### Transform layer (`<catalog>.<transform_schema>`)

Each transform table has a quarantine table `<table>_quarantine`: the rows that failed one or more of the table's drop expectations, every source column, `_failed_expectations` (array of the failed rule names) and `_ingested_at` (refresh timestamp). Quarantine tables are empty when nothing fails. Rows are evaluated on a temporary view `<table>_candidates`, which feeds both the table and its quarantine.

| Table | File | Grain | Sources |
| --- | --- | --- | --- |
| `t_claim` | `transform/t_claim.sql` | `claim_id` | `published.loss_claims`, `published.claim_policy`, `raw.pas_policy`, `raw.client_party` |
| `t_claim_financials` | `transform/t_claim_financials.sql` | `loss_claims_financial_detail_id` (claim x participation x currency) | `published.loss_claims_financial_detail`, `t_claim` |
| `t_claim_interest` | `transform/t_claim_interest.sql` | `claim_id` x `currency_code` x `interest` | `transform.int__eclipse_claims_rebuilt`, `t_claim` |
| `t_policy` | `transform/t_policy.sql` | `policy_id` | `raw.pas_policy`, `raw.client_party`, `t_claim` |
| `t_fx_rate` | `transform/t_fx_rate.sql` | `currency_code` x `rate_type` x `effective_date` | `raw.fx_rates` |
| `t_client` | `transform/t_client.sql` | `party_id` | `raw.client_party` |

Pipeline-only datasets (not published): temporary view `fx_rate_as_of` (latest `fx_rate_type` rate on or before `valuation_date`, one row per currency) and the private check views `t_claim_interest_ties_check` and `t_fx_rate_fresh_check`.

`transform.stg__eclipse_loss` is in the source scope for lineage only: no amount is read from it (Gate 1 `staging_claim_filter` = `follow_curated_layers`), so the pipeline has no dataset on it.

### Published layer (`<catalog>.<published_schema>`)

| Table | File | Grain | Content |
| --- | --- | --- | --- |
| `claim_loss` | `published/claim_loss.sql` | `claim_id` x `currency_code` x `interest` | Paid, outstanding, incurred gross, recoveries, incurred net in original currency and USD; underwriting year, client, conveyance, interest, general average flag, status, policy; FX rate type, rate date, rate, valuation date |
| `policy_loss_ratio` | `published/policy_loss_ratio.sql` | `policy_id` | Written gross premium (native and USD), incurred gross / net and paid in USD, the same split into general average (`*_ga_usd`) and the rest (`*_ex_ga_usd`), claim count. Ratios are computed at query time, not stored |
| `claim_loss_by_client_year_currency` | `published/claim_loss_by_client_year_currency.sql` | `client_id` x `underwriting_year` x `currency_code` | Native incurred, paid, outstanding at the grain of the `client_incurred_claims` control (`client_id` is the local party id as a string) |
| `dim_client` | `published/dim_client.sql` | `client_party_id` | Client name, global party id (reference only), broker office flag |
| `dim_policy` | `published/dim_policy.sql` | `policy_id` | Policy number, inception, expiration, underwriting year, premium currency, HERETO share, gross premium, client |

## Expectations

Actions follow the design: warn = `EXPECT`, drop = `ON VIOLATION DROP ROW` (row goes to the quarantine table), fail = `ON VIOLATION FAIL UPDATE`. The design's data quality budget is 0 failing rows for every rule.

| Table | Rule | Condition | Action |
| --- | --- | --- | --- |
| `t_claim` | `claim_has_policy` | `policy_id IS NOT NULL` (claim_policy -> pas_policy match) | drop |
| `t_claim` | `claim_has_client` | `client_party_id IS NOT NULL` (client_party match) | drop |
| `t_claim` | `accident_in_policy_period` | `accident_date BETWEEN policy_inception AND policy_expiration` | warn |
| `t_claim` | `claim_key_unique` | one row per `claim_id` (on `t_claim_candidates`) | fail |
| `t_claim_financials` | `incurred_equals_paid_plus_outstanding` | `abs(incurred_total - (paid_total + outstanding_total)) <= 0.005` | warn |
| `t_claim_financials` | `amounts_not_negative` | paid, outstanding, incurred totals `>= 0` | warn |
| `t_claim_financials` | `known_currency` | `currency_code IN ('USD','GBP','EUR')` | drop |
| `t_claim_financials` | `claim_exists` | claim in `t_claim` | drop |
| `t_claim_financials` | `is_current` | `is_current` is true | drop |
| `t_claim_interest` | `known_interest` | `interest IN ('cargo','expenses','general average')` | drop |
| `t_claim_interest` | `claim_exists` | broker claim number matches a `t_claim` claim | drop |
| `t_claim_interest` | `amounts_not_negative` | `paid >= 0 AND outstanding >= 0` | warn |
| `t_claim_interest` | `ties_to_financials` | per claim x currency, interest paid and outstanding equal `t_claim_financials` within 1.0 (on `t_claim_interest_ties_check`) | warn |
| `t_policy` | `premium_positive` | `gross_premium > 0` | drop |
| `t_policy` | `inception_present` | `inception IS NOT NULL AND expiration >= inception` | drop |
| `t_policy` | `premium_currency_usd` | `currency_code = 'USD'` | warn |
| `t_policy` | `policy_has_client` | `client_party_id IS NOT NULL` | warn |
| `t_fx_rate` | `rate_positive` | `rate_to_usd > 0` | drop |
| `t_fx_rate` | `rate_fresh` | as-of rate at most `fx_max_age_days` (31) days before the valuation date (on `t_fx_rate_fresh_check`) | warn |
| `t_client` | `party_key_unique` | one row per `party_id` (on `t_client_candidates`) | fail |

The two fail rules sit on the candidate view, so a duplicate key stops the update before the table is written. `ties_to_financials` and `rate_fresh` compare datasets or aggregate rows, so they sit on private check views; a warning there does not change the tables.

## How the Gate 1 answers are implemented

| Decision id | Answer | Implementation |
| --- | --- | --- |
| `source_table_scope` | 8 source tables | The pipeline reads exactly these tables through `source_catalog`; `stg__eclipse_loss` is lineage only (see above) |
| `claim_amount_source` | `curated_financial_detail` | `t_claim_financials` from `published.loss_claims_financial_detail` (current rows) feeds the control-grain table; `t_claim_interest` must tie to it (`ties_to_financials`) |
| `general_average_split` | `interest_section_of_claim` | `t_claim_interest.interest` and `is_general_average`; `claim_loss` keeps the interest grain; `policy_loss_ratio` has `*_ga_usd` and `*_ex_ga_usd` |
| `underwriting_year_definition` | `policy_inception_year` | `underwriting_year = year(pas_policy.inception)` in `t_claim` and `t_policy`, carried to every published table |
| `client_grain` | `local_party` | `client_party_id` = `client_party.party_id`; `global_party_id` is never a join key; `claim_loss_by_client_year_currency.client_id` is the local party id |
| `precedent_seed_cargo_demo_earned_premium_denominator` | `change` | Denominator is written gross premium: `t_policy.gross_premium`, `policy_loss_ratio.gross_premium_usd` |
| `earned_premium_source` | `not_available` | No earned premium column or earning pattern |
| `premium_client_attribution` | `claim_client_then_insured_name` | `t_policy.client_party_id`: the single client of the policy's claims, else the one non-broker party whose name equals `pas_policy.insured_name`; `client_attribution` records which (`policy_has_client` warns when neither applies) |
| `precedent_seed_cargo_demo_currency_conversion` | `change` | Original currency amounts kept next to `*_usd` amounts in `claim_loss` |
| `fx_rate_type` | `eclipse` | Parameter `fx_rate_type` = `ECLIPSE`; `claim_loss.fx_rate_type` |
| `fx_rate_date` | `valuation_date_as_of` | `fx_rate_as_of`: latest rate on or before `valuation_date`; `claim_loss.fx_rate_date`, `valuation_date` |
| `original_currency_loss_ratio` | `usd_ratio_with_original_amounts` | Ratio inputs in USD in `policy_loss_ratio`; original currency loss amounts in `claim_loss` |
| `net_of_recoveries` | `gross_minus_recoveries` | `incurred_net = incurred_gross - recoveries` in `claim_loss` (and USD); recoveries from `t_claim_financials.recovered_total`, spread over a claim's interest rows in proportion to incurred; 0 today |
| `staging_claim_filter` | `follow_curated_layers` | Claims come from `published.loss_claims` only; the 4 staging-only claims are not loaded |
| `conveyance_source` | `proceed_without` | Known gap: `conveyance = 'unknown'` on every row (kept as a column per the design so a future source can fill it) |
| `control_client_incurred_claims` | `accept` | `claim_loss_by_client_year_currency` at the control grain; reconciled in the reconciliation wave |
| `join_failed_loss_claims_to_client_party_global` | `accept` | Not used: clients join on the local `party_id` |
| `join_failed_stg_to_client_party_global` | `accept` | Not used (no dataset on `stg__eclipse_loss`) |
| `join_failed_stg_to_client_party` | `accept` | Not used (no dataset on `stg__eclipse_loss`) |
| `precedents_carry_over` | `seed_cargo_demo/ibnr_excluded` | Incurred is paid + outstanding only; no IBNR anywhere in the pipeline |
| `precedents_not_applicable` | `seed_cargo_demo/net_of_reinsurance`, `seed_hull_demo/claim_count_basis` | Not applied: amounts are not net of reinsurance; `claim_count` is the distinct count of claims per policy |

## Change requests

None. `reviews/decisions.yaml` (21 entries, checked 2026-12-23) has no entry with `status: requested`, of pipeline kind or any other; every entry is `status: current` from Gate 1 round 1. Gate 2 has not run yet. Later sessions add each requested Gate 1 or Gate 2 pipeline entry here with its id and where it is implemented, and keep resolved ones.
