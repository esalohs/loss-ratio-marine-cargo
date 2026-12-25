# Session 08 (wave 4): Genie Agent Curation

Run 704719560704888, job 748118729338354, task w4_session, mode edit, continuation 0, branch genie-build-development-v4 (checked read-only), 2026-12-25. Status: pass.

The UC skill `genie_build_session_runner` could not be loaded, so the bundle fallback SKILL.md was followed. The task skill `ontology-agent-curation` loaded by name. SDK `genie_ontology_modeled_knowledge_sdk` `__version__` 0.1.16, installed from the released wheel.

## Agent plan

* Registered views (docs/registration/registration_results.md): 3 of 3 manifest entries. `max_metric_views_per_agent` 30, `effective_max_per_agent` 30, `config.config_warnings(sdk_config)` returned no warnings.
* `plan_agents(mvs, max_per_agent=30)`: one agent, `marine_cargo_loss_ratio_agent`, with all 3 views (tokenized `${target_catalog}.${target_schema}.<view>`): mv_marine_cargo_loss_ratio_claim_financials (claims), mv_marine_cargo_loss_ratio_excluded_records (data_quality_controls), mv_marine_cargo_loss_ratio_policy (underwriting). No split, no related agents.

## Agent content

Sample questions (9), each traced to a KPI in docs/research/02_kpi_definitions.md and answerable from the agent's views (checked with read-only queries on the dev views):

| Question | KPI | View |
|---|---|---|
| Gross incurred loss ratio by underwriting year | Gross Incurred Loss Ratio | policy |
| Overall loss ratio, mature versus immature years | Gross Incurred Loss Ratio + maturity rule | policy |
| Earned and gross written premium by underwriting year | Earned Premium, Gross Written Premium | policy |
| Paid losses versus outstanding reserves by underwriting year | Paid Losses, Outstanding Reserves | policy |
| Policies with no claims per underwriting year | nil-claim rule (premium kept in denominator) | policy |
| Open claims by underwriting year | Claim Count | claim_financials |
| Incurred losses in USD by claim currency | Incurred Losses | claim_financials |
| Written premium loss ratio versus earned basis (ratio) | Written-Premium Loss Ratio, Gross Incurred Loss Ratio | policy |
| Records excluded or flagged, and why | Excluded-record flags | excluded_records |

Text instructions: none. Every candidate (loss ratio default basis, underwriting year vs loss year, immature years, cargo-only class, ACE already inside paid/outstanding, empty exclusions list, premium only at policy grain) is already in the metric view synonyms or comments. docs/context/ has no supplemental inputs.

Example SQL (multi-step only, `MEASURE()` syntax, tokenized):
1. Period-over-period: change of the gross incurred loss ratio from each underwriting year to the next (CTE + LAG).
2. Top-N with ranking: 5 policies with the highest incurred losses and their loss ratio (CTE + RANK + QUALIFY).
Both pass `EXPLAIN` on the dev warehouse after rendering (no planning error) and return rows.

Join specs: none. The only verified relationship (claim_financials -> policy_loss_ratio, many_to_one, data_model_summary.md) is already modeled inside the claim_financials metric view. The policy -> loss_ratio_by_year_class relationship is a check, not a modeling join, and that table is not a metric view. excluded_records has no verified join (0 rows).

## Files

* `ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json` (new): written with the workspace import API (RAW, overwrite); read-back sha256 dcbdc072dc8e5bbe6aeb5de3aeb16eacbaacd5f177accb868619c1b81a617ddf matches the `space_to_json` text.
* `ontology-genie-agents/resources/genie_agents.yml`: the template `ontology_agent` entry replaced by `marine_cargo_loss_ratio_agent` (same warehouse_id, parent_path, permissions; file_path `../.rendered/marine_cargo_loss_ratio_agent.geniespace.json`). No placeholder agent file existed in agents/, so nothing to delete.
* `docs/domain_manifest.yml` (new, **proposal only**): content of `geniespace.domain_manifest(plans, descriptions)` (equal on read-back). One domain, three subdomains (claims, data_quality_controls, underwriting), all pointing at the one agent. Creating Unity Catalog domains is opt-in by the owner; no domain API was called. Written with the workspace file tool rather than `write_domain_manifest` (workspace files are not written from code); the YAML text is the one `write_domain_manifest` produced.
* Render output `ontology-genie-agents/.rendered/marine_cargo_loss_ratio_agent.geniespace.json` (gitignored, not committed) refreshed by the README render step (plan task 5).

## Checks

| Check | Result | Detail |
|---|---|---|
| validate_space | pass | no problems; 3 data sources (limit 30); re-checked on the file read back from the workspace |
| Views registered | pass | all 3 identifiers in registration_results.md |
| Tokenized | pass | no catalog/schema literal (`crb_we`, `dev_ethan_lee`, `marine_cargo_published`) and no 16-hex warehouse id in the committed file |
| render --check | pass | `geniespace render agents .rendered --params ../docs/registration/resolved_target.json --check` exit 0: target schema and 3 identifiers resolve (run in-process; a subprocess run failed on notebook auth, not on the files) |
| Example SQL EXPLAIN | pass | 2 of 2 SUCCEEDED, no planning error |
| bundle validate --strict (ontology-genie-agents, dev) | pass | Validation OK |
| bundle validate --strict (ontology-metric-views, dev) | pass | Validation OK |

No deploy, no Genie API write, no Git command, no memory write.

## Notes for later sessions

* Session 09 (deployment): resource key `marine_cargo_loss_ratio_agent`; re-run the render step before deploy. First sample question (for the probe): the first entry of `config.sample_questions` in file order is "What is the gross incurred loss ratio by underwriting year?".
* Data facts relevant to answers: the excluded_records view is empty today; underwriting year 2026 has a loss ratio of 0 (no incurred yet); class of business has only `cargo`.
