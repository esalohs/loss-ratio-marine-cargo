# Session 05 (wave 2): Metric View YAML Synthesis

Run 805753520535037, job 785333219492821, task w2_session, branch genie-build-development, 2026-12-23. Mode edit. Skill `ontology-mv-synthesis` (v1.1 rules). SDK wheel 0.1.14 installed from the releases volume; `genie_ontology_modeled_knowledge_sdk.__version__` = `0.1.14`.

Data engineering is on, so the views are built on the published tables in `${source_catalog}.${source_schema}` (registered as `crb_we_marine_uat.dev_ethan_lee_published_v2`), using `docs/data_profiles/published/` and `reviews/decisions.yaml`. Only read-only SQL was run. Nothing was registered and no Git command was run.

## Files written

* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claims.yml` (subdomain claims)
* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy_loss_ratio.yml` (subdomain loss_ratio)
* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_client_statement.yml` (subdomain claims)
* `ontology-metric-views/metric_views/manifest.json` (3 entries, sorted by name; content identical to `manifest.write_manifest` output)

## Views

| view | source (grain) | joins | dimensions | measures |
|---|---|---|---|---|
| mv_marine_cargo_loss_ratio_claims | claim_loss (claim x currency x interest, 670 rows) | dim_policy, dim_client (many_to_one) | 14 | 17 |
| mv_marine_cargo_loss_ratio_policy_loss_ratio | policy_loss_ratio (policy, 219 rows) | dim_policy (one_to_one, declared many_to_one + rely), dim_client (many_to_one) | 12 | 18 |
| mv_marine_cargo_loss_ratio_client_statement | claim_loss_by_client_year_currency (client x UW year x currency, 220 rows) | dim_client (many_to_one) | 4 | 4 |

Every join is in `data_model_summary.md` with orphan_rate 0.0 and carries a `# verified:` comment, `cardinality` and `rely.at_most_one_match`. A read-only test of the same joins returned the base row count for every view (670, 219, 220): no inflation.

The research proposal (`05_domain_subdomain_proposal.md`) listed four views on the original sources. With the published tables they collapse as follows:

* `mv_marine_cargo_general_average`: general average has the same grain as the claims view, so it is GA-filtered measures there (`FILTER (WHERE is_general_average)`) and `*_ga_usd` / `*_ex_ga_usd` measures in the loss ratio view, not a separate view.
* `mv_marine_cargo_premium`: premium is at policy grain, the same as `policy_loss_ratio`, so Gross Written Premium lives in the loss ratio view. The premium subdomain therefore has no view of its own.
* Added `mv_marine_cargo_loss_ratio_client_statement` for the control grain (client x year x currency), which reconciles to the authoritative client incurred claims statement.

## KPI -> view mapping

| KPI (02_kpi_definitions.md) | view | measure(s) |
|---|---|---|
| Incurred Loss / Gross Incurred Loss | claims | Gross Incurred Loss (USD), Gross Incurred Loss (Original Currency) |
| Net Incurred Loss | claims | Net Incurred Loss (USD), Net Incurred Loss (Original Currency) |
| Paid Loss | claims | Paid Loss (USD), Paid Loss (Original Currency) |
| General Average Incurred | claims | General Average Incurred (USD), General Average Paid (USD), General Average Claim Count |
| Claim Count | claims | Claim Count (distinct claim_id) |
| Gross Written Premium | policy_loss_ratio | Gross Written Premium (USD), Gross Written Premium Carrier Share (USD) |
| Loss Ratio / Gross Loss Ratio | policy_loss_ratio | Gross Loss Ratio |
| Net Loss Ratio | policy_loss_ratio | Net Loss Ratio |
| Paid Loss Ratio | policy_loss_ratio | Paid Loss Ratio |
| GA split of the loss ratio | policy_loss_ratio | Gross/Net Loss Ratio excl General Average, General Average Loss Ratio |
| Earned Premium | none | not computable: no earned premium in any source (Gate 1 decision) |

The loss ratio view also repeats the USD loss amounts at policy grain because the ratios need them as numerators; the claims view is the home of those KPIs. The client statement view holds the statement-basis amounts (`Statement Incurred/Paid/Outstanding (Original Currency)`, `Statement Claim Count`).

Ratios are `MEASURE(loss) / NULLIF(MEASURE(premium), 0)`, fraction 0-1, `format: percentage`. No share-of-total measures were needed.

## Read-only checks of the measure expressions

The dimension and base-measure expressions were run as plain SQL over the same joins (serverless, read-only):

* claims: Claim Count 223, Open Claim Count 2, Gross Incurred (original currency) 24,668,994.00, Paid 24,598,994.00, Outstanding 70,000.00, Gross Incurred USD 25,233,969.99, GA incurred USD 91,000, recoveries 0. These match the published profiles and the control totals.
* policy_loss_ratio: Policy Count 219, Claim Count 223, Gross Written Premium USD 136,000,000, Gross Incurred USD 25,233,969.99 (overall gross loss ratio 0.1855). The gross loss ratio by underwriting year (2021 0.4634, 2022 0.0350, 2023 0.0470, 2024 0.0653, 2025 0.0378, 2026 0.0000) matches the test in `docs/design/pipeline_design.md`.
* client_statement: incurred 24,668,994.00, paid 24,598,994.00, outstanding 70,000.00, Statement Claim Count 224 (one claim is recorded in two currencies, so it counts twice across currencies; the comment says so).

## Materialization ranking

Thresholds: fact rows >= 10M, joins >= 3, or a headline KPI. The published `data_model_summary.md` lists no materialization candidates.

| view | fact rows | joins | joins x rows | headline KPI | materialize |
|---|---|---|---|---|---|
| mv_marine_cargo_loss_ratio_claims | 670 | 2 | 1,340 | no | no |
| mv_marine_cargo_loss_ratio_client_statement | 220 | 1 | 220 | no | no |
| mv_marine_cargo_loss_ratio_policy_loss_ratio | 219 | 2 | 438 | loss ratio | no: 219 source rows, already a materialized view upstream |

No `materialization:` block was written.

## Owner decision notes

* Loss ratio denominator: written gross premium at 100% share (USD) is used as a proxy because earned premium is not available (Gate 1). Every ratio comment says so. If earned or final adjusted premium becomes available, add a separate measure per basis rather than changing these.
* Gross vs net: Net = gross - recoveries (Gate 1), but recoveries are 0 in every row today, so Net Loss Ratio equals Gross Loss Ratio. Both are kept, one measure per basis.
* Original-currency loss ratio: ratios are in USD only (Gate 1 decision `original_currency_loss_ratio`); loss amounts are also exposed in original currency, to be read grouped by Original Currency.
* Client Name is exposed as a dimension (from `dim_client.client_name`, which the profile marks as sensitive and whose values it withholds). It is needed for loss ratio by client. The owner may want to drop it or apply a column mask before Genie Agents are shared.
* Conveyance is left out of every view (`conveyance_source = proceed_without`): the column is always `unknown`. Known gap.

## Data quality caveats (carried into comments)

* `conveyance` is always `unknown` (not exposed).
* `recoveries` is always 0, so net equals gross.
* `global_party_id` is not unique (two local parties share one); the views use the local `client_party_id` only.
* Two policies have inception 2026-01-01 (underwriting year 2026, premium 1,000,000, no claims yet): loss ratio 0 for 2026.
* Original-currency amounts must not be added across currencies; use the USD measures for ratios and totals.
* USD conversion uses the ECLIPSE rate of 2026-11-30, the latest on or before the valuation date 2026-12-20.

## Validation

* `python -m genie_ontology_modeled_knowledge_sdk.mv_yaml validate metric_views` (from `ontology-metric-views/`): exit 0, 3 files, 0 errors, 0 warnings.
* MV004: no `source:` or `joins[].source` line without the `${source_catalog}.${source_schema}.` token prefix.
* `manifest.validate_manifest_json` on the written manifest: no problems; 3 entries, sorted by name, listing every `*.yml`.
* `mv_yaml.render_ddl` rendered every view with all tokens resolved.
* `databricks bundle validate --strict --target dev` in `ontology-metric-views/`: Validation OK.
* Platform dry run (`CREATE OR REPLACE VIEW ... WITH METRICS` on a scratch schema): skipped. This session has no `sql.ddl` authorization, so registration-time checks of the YAML (format blocks, `MEASURE()` references) happen in the `register_metric_views` job.

## Next

* Register with the `register_metric_views` job (later wave), then run its smoke and cardinality tests.
* Owner: confirm the Client Name exposure and the written-premium proxy wording.
