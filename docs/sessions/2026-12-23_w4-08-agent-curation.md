# Session 08 (wave 4): Genie Agent Curation

Build run 805753520535037, job 785333219492821, task w4_session, branch `genie-build-development` (head a242566), continuation 0. Mode edit. Skill `ontology-agent-curation` (loaded by name). SDK wheel 0.1.14 installed from the releases volume; `genie_ontology_modeled_knowledge_sdk.__version__` = `0.1.14`. No deploy, no Genie API writes, no Git commands.

## Plan

* Inputs: `manifest.json` (3 views), `docs/registration/registration_results.md` (all 3 registered, smoke and cardinality pass), `docs/registration/resolved_target.json`.
* `max_metric_views_per_agent` = 30, `effective_max_per_agent` = 30, `config_warnings` = none.
* `plan_agents` result: one agent, `marine_cargo_loss_ratio_agent` (3 views <= 30). Subdomains claims (claims, client_statement) and loss_ratio (policy_loss_ratio) both point at it in the domain manifest. This matches the research proposal (one agent expected).

## Agent content

Sample questions (10), each traced to a KPI in `docs/research/02_kpi_definitions.md`:

| Question | KPI | View |
|---|---|---|
| What is the gross loss ratio by underwriting year? | Gross Loss Ratio | policy_loss_ratio |
| What is the gross incurred loss in USD by client for underwriting year 2024? | Gross Incurred Loss | claims |
| How many open claims are there by underwriting year? | Claim Count | claims |
| What is the general average incurred and paid in USD by underwriting year? | General Average Incurred | claims |
| What is the gross loss ratio excluding general average compared with the general average loss ratio by underwriting year? | Gross Loss Ratio, GA split | policy_loss_ratio |
| What is the paid loss ratio and gross written premium for each client? | Paid Loss Ratio, Gross Written Premium | policy_loss_ratio |
| What are the statement incurred, paid and outstanding amounts by client and currency for underwriting year 2023? | Incurred / Paid Loss (client statement) | client_statement |
| What is the average gross incurred per claim in USD by interest section? | Incurred Loss / Claim Count (severity) | claims |
| Which 10 clients have the highest gross loss ratio? | Gross Loss Ratio | policy_loss_ratio |
| How did the gross loss ratio change from each underwriting year to the next? | Gross Loss Ratio | policy_loss_ratio |

Text instructions (2), each for something a metric view cannot express:

* Earned / final adjusted premium are not available; answer with written gross premium and say it is a proxy. Reason: the MV comments describe the proxy, but a request for an "earned premium loss ratio" is a behaviour rule (answer and disclose), not a measure. Gate 1 decision earned_premium_source.
* Conveyance is not available; say so instead of substituting another dimension. Reason: conveyance is left out of every view (Gate 1 conveyance_source = proceed_without), so no MV synonym can carry it.

Example SQL (2, multi-step only, `MEASURE()` syntax, tokenized): top 10 clients by Gross Loss Ratio (ranking) and Gross Loss Ratio change year over year (`LAG` window). Both rendered against the resolved target passed `EXPLAIN` and returned rows (read-only); the yearly ratios (2021 0.4634, 2022 0.0350, 2023 0.0470, 2024 0.0653, 2025 0.0378) match session 05 and the pipeline design.

Join specs: none. The views have different grains (claim section, client x year x currency, policy); the verified joins in `docs/data_profiles/published/data_model_summary.md` are between base tables and are already inside each view's YAML. A Genie join between metric views would repeat policy-grain premium per claim row.

## Files

* `ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json` (written with the workspace import API, RAW; read-back sha256 matches `space_to_json`).
* `ontology-genie-agents/resources/genie_agents.yml`: template `ontology_agent` entry replaced by `marine_cargo_loss_ratio_agent` (same warehouse, parent path and permissions; `file_path: ../.rendered/marine_cargo_loss_ratio_agent.geniespace.json`). No old placeholder agent file existed.
* `docs/domain_manifest.yml` (from `write_domain_manifest`). **Proposal only**: creating UC domains/subdomains is opt-in for the owner.
* `ontology-genie-agents/.rendered/marine_cargo_loss_ratio_agent.geniespace.json`: render step output from the README (gitignored, not committed, not counted as a changed file).

## Checks

| Check | Result |
|---|---|
| `validate_space` on the committed file | pass (0 errors) |
| <= max_metric_views_per_agent views, all registered | pass (3 of 30; all 3 in registration_results.md) |
| No literal catalog, schema or warehouse id in the committed agent file | pass |
| `geniespace render agents .rendered --params ../docs/registration/resolved_target.json --check` | pass (target schema and 3 identifiers resolve; exit 0; run in-process via `geniespace.main` because a subprocess could not use notebook auth) |
| `bundle validate --strict --target dev` in `ontology-genie-agents/` | pass (Validation OK) |
| Example SQL `EXPLAIN` on rendered SQL | pass (2 of 2) |

## Notes for later sessions

* Session 09 (deploy): re-run the render step before `bundle deploy` (`.rendered/` is gitignored).
* Owner: Client Name is exposed in all three views (flagged by session 05); decide on masking before sharing the agent.

## Requests

None.
