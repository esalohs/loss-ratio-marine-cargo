# Session 05 (wave 2): Metric View Synthesis

Run 704719560704888, job 748118729338354, task w2_session, mode edit, continuation 0, branch genie-build-development-v4 (head 95ef232635385a142f49e2e7e48b1f244cae745b), 2026-12-25. Status: pass.

The UC skill `genie_build_session_runner` could not be loaded, so the bundle fallback SKILL.md was followed. The task skill was `ontology-mv-synthesis`. The data-engineering flag is on, so the views use the published tables (`${source_catalog}.${source_schema}` = the dev published schema in sdk_config.json source_schemas). The design inputs were docs/data_profiles/published/, reviews/decisions.yaml and docs/design/pipeline_design.md, not the profiles of the original sources.

## Files written (owned path ontology-metric-views/metric_views/**)

* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy.yml`: subdomain underwriting, source `policy_loss_ratio`, policy grain, no joins.
* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claim_financials.yml`: subdomain claims, source `claim_financials`, claim participation x currency grain, one verified join to `policy_loss_ratio`.
* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_excluded_records.yml`: subdomain data_quality_controls, source `excluded_records`, no joins.
* `ontology-metric-views/metric_views/manifest.json`: 3 entries, sorted by name.

Nothing was registered, and no DDL or Git command was run.

## Design

| View | Business process / grain | Source | Joins |
|---|---|---|---|
| mv_marine_cargo_loss_ratio_policy | Premium and losses per policy (219 rows, 10 nil-claim policies) | policy_loss_ratio | none |
| mv_marine_cargo_loss_ratio_claim_financials | Claim financial positions (447 rows, 223 claims) | claim_financials | policy_loss_ratio (many_to_one, rely at_most_one_match) |
| mv_marine_cargo_loss_ratio_excluded_records | Excluded / flagged records per rule (0 rows today) | excluded_records | none |

* The loss ratio is defined only on the policy view. Premium is already at policy grain there, so policies with no claims stay in the denominator. Reading premium through claim_financials would repeat it once per claim row (fan-out warning in data_model_summary.md).
* `loss_ratio_by_year_class` is not used as a source. It mixes grains (row_type class / year_total / portfolio_total), and its year and portfolio rows are exactly what the policy view returns when grouped by Underwriting Year or not grouped. The summary advised against modeling the policy -> loss_ratio_by_year_class join, so it was not modeled.
* Join `claim_financials -> policy_loss_ratio on policy_id`: verified in data_model_summary.md (many_to_one, orphan_rate 0.0). Re-checked today with read-only SQL: 447 left rows, 447 matched, at most 1 policy row per key, and incurred unchanged after the join (25,233,969.99). The join adds Policy Number and Maturity Status only.
* excluded_records has 0 rows, so its policy_id / claim_id links cannot be verified. No join and no rely were added.
* The subdomains are the ones in docs/research/05_domain_subdomain_proposal.md. The policy view is placed in underwriting because its source and grain are the policy (premium) table. The glossary term Gross Incurred Loss Ratio lists subdomain claims. See owner decision 1.

## KPI -> view mapping

| KPI (docs/research/02_kpi_definitions.md) | View | Measure |
|---|---|---|
| Gross Incurred Loss Ratio (headline) | mv_marine_cargo_loss_ratio_policy | Gross Incurred Loss Ratio |
| Incurred Losses | mv_marine_cargo_loss_ratio_policy | Incurred Losses (also claim view for claim-level detail) |
| Paid Losses | mv_marine_cargo_loss_ratio_policy | Paid Losses (also claim view) |
| Outstanding Reserves | mv_marine_cargo_loss_ratio_policy | Outstanding Reserves (also claim view) |
| Allocated Claims Expenses | mv_marine_cargo_loss_ratio_policy | Allocated Claims Expenses (memo, already inside paid and outstanding) |
| Recoveries | mv_marine_cargo_loss_ratio_policy | Recoveries (also claim view) |
| Earned Premium | mv_marine_cargo_loss_ratio_policy | Earned Premium |
| Gross Written Premium | mv_marine_cargo_loss_ratio_policy | Gross Written Premium |
| Paid Loss Ratio | mv_marine_cargo_loss_ratio_policy | Paid Loss Ratio |
| Claim Count | mv_marine_cargo_loss_ratio_policy | Claim Count (sum of distinct claims per policy); claim view: COUNT(DISTINCT claim_id) |
| Written-Premium Loss Ratio (IUMI basis) | mv_marine_cargo_loss_ratio_policy | Written Premium Loss Ratio |
| Ultimate Loss Ratio | not modeled | Not computable: there is no IBNR or development data |
| Excluded / flagged records (exceptions) | mv_marine_cargo_loss_ratio_excluded_records | Exception, Excluded and Flagged Record Count |

The base measures appear in both the policy and claim views because they serve different grains. A KPI's canonical home is the view listed first.

The ratios are CASE-guarded: null where the denominator is <= 0, per the domain rule. Each is computed as a sum over a sum through MEASURE(); the per-row `loss_ratio` column is never aggregated. Each ratio has format percentage and the comment "fraction 0-1".

## Materialization ranking

| View | Source rows | Joins | Headline KPI | Signal met | Block added |
|---|---|---|---|---|---|
| mv_marine_cargo_loss_ratio_policy | 219 | 0 | yes | headline KPI only | no |
| mv_marine_cargo_loss_ratio_claim_financials | 447 | 1 | no | none | no |
| mv_marine_cargo_loss_ratio_excluded_records | 0 | 0 | no | none | no |

No materialization blocks were added. The largest source has 447 rows (the threshold is >= 10M) and no view has >= 3 joins. The policy view's only signal is the headline-KPI one, and on 219 rows a materialized aggregate would only add refresh cost and staleness without measurably speeding queries. If the books grow past the row threshold, re-rank and add materialization to the policy view first.

## Owner decision notes

1. Policy view subdomain: underwriting (source/grain) vs claims (glossary subdomain of Gross Incurred Loss Ratio). Underwriting was chosen. Moving the file to the claims subdomain is a one-line header change.
2. Two loss-ratio bases: earned premium (headline, per the domain context and decision earned_premium_basis) and written premium (IUMI benchmark). Both are separate measures. Only the earned basis is the headline KPI.
3. Allocated claims expenses: claim_financials has no ace_incurred column, so ACE is exposed only on the policy view, as a memo. Per decision ace_treatment it is already inside paid and outstanding and is not added to incurred.
4. Immature years (2025, 2026 at the 2026-12-20 valuation) are exposed as the dimensions Is Immature / Maturity Status, not filtered out. Consumers should filter or caveat them.
5. Native-currency measures on the claim view are only meaningful within one currency. Their comments say so.

## Checks

| Check | Result | Detail |
|---|---|---|
| SDK installed | pass | genie_ontology_modeled_knowledge_sdk `__version__` 0.1.16 from the released wheel |
| mv_yaml validate metric_views (bundle root) | pass | exit 0: 3 files, 0 errors, 0 warnings (run before and after writing the manifest) |
| manifest build/validate | pass | build_manifest == written manifest.json; validate_manifest_json returned no problems; sorted by name; lists all 3 *.yml |
| No literal catalog in source / joins[].source (MV004) | pass | tokens only; no `crb_we` string in any YAML |
| render_ddl static check | pass | dev values leave no unresolved `${` in any of the 3 rendered DDLs |
| Join cardinality re-check (read-only SQL) | pass | 447 -> 447 rows, right key unique, incurred unchanged |
| Measure logic re-check (read-only SQL) | pass | 219 policies, EP 135,969,863.01, incurred 25,233,969.99, 223 claims, LR 0.185585, 10 nil-claim policies: matches the published profile |
| bundle validate (ontology-metric-views, target dev) | pass | Validation OK |
| Platform dry run / EXPLAIN (optional) | skipped | No sql.ddl owner authorization for this session; nothing was created |

manifest.json was written with the workspace file edit tool, using content identical to `manifest.build_manifest("metric_views")`. Workspace files are not written from code, so `write_manifest` was not called. Equality and validate_manifest_json were checked afterwards.

## Assumptions

* The bundle variables `source_catalog` / `source_schema` resolve to the dev published schema through the existing dev overrides. The overrides file was not read or edited.
* The excluded_records `action` values are `excluded` | `flagged`, as given in pipeline_design.md. The table is empty today, so they could not be observed.
