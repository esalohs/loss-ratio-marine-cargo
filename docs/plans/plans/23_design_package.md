# Session 23: Pipeline Design & Gate 1 Review Package

## Scope
Design the transform and published tables for `loss_ratio_marine_cargo` and write the Gate 1 review round: the evidence (`README.md`) and the answer sheet (`questions.yaml`) the owners fill in. Nothing is built until Gate 1 is signed off.

## Context
* Inputs: `docs/scope/`, `docs/data_profiles/` (including `joins.json`), `docs/joins/join_proofs.md` and `docs/joins/joins.json`, `docs/reconciliation/controls/`, `docs/research/`, `docs/context/`, `docs/plans/de_sources.json` (destination schemas, request, pinned decisions), `reviews/decisions.yaml`.
* Round number: 1 + the highest existing `reviews/gate1-design/round-<n>/`. For round 2 and later, read the previous round's answers first and change the design to match; do not ask an answered question again unless the answer created a new choice.
* Round 2 and later, the ledger: `wtw-agentic-de continue` resumes here when Gate 1 was not approved, or was approved with answers that ask for a change, so session G1 did not record that round. Before anything else, if the previous round's answers are not in `reviews/decisions.yaml`, append them as plan G task 2 does (`status: requested` with the `change` for each answer that asks for one). After the design is changed, set `resolution` on every `requested` Gate 1 entry: `done` (where the design implements it), `deferred` or `failed` (the reason), with `round` and `wave: d3`. `wtw-agentic-de open-requests --gate design` must exit 0. This is the only ledger edit this session makes.
* Answer sheet schema: `review_questions.schema.json` in the installed SDK (`genie_ontology_modeled_knowledge_sdk/schemas/`). Question types: `choice`, `confirm_list`, `free_text`, `data_gap`, `finding`. Every answer starts `null`; `sign_off` fields start `null`. Dates are quoted strings.
* Layers: **transform** holds cleaned, deduplicated and matched tables with data quality expectations; rejected rows go to `<table>_quarantine` in the same schema. **published** holds the final business tables the metric views read.
* Read-only SQL (to test rules against the data and the controls).
* Owner glossary: `docs/glossary/README.md` (written by `init`) lists the default-glossary terms this project overrides. `wtw-agentic-de shared-glossary --dry-run --out-dir reviews/gate1-design/round-<n>` compares the shared terms with the pages already in the shared domain and changes nothing. Its `differs` rows are shared pages whose wording is not the glossary's. `docs/context/glossary_conflicts.md` (session 03, may be absent) lists supplemental files that define an owner term differently.

## Tasks
1. Write `docs/design/pipeline_design.md`:
   * one section per **transform** table: sources, grain, keys, cleaning and dedup rules, matching rules (from the join proofs), expectations (name, condition, action `warn` / `drop` / `fail`, and the number of rows it fails today, from a test query) and its quarantine table;
   * one section per **published** table: grain, keys, measures, dimensions, which transform tables feed it;
   * for each authoritative control: the rule that reproduces it, the totals your test query got against the control's totals, and whether that is within tolerance.
2. Generate the diagram of the measured joins into the round folder, in Python:
   `genie_ontology_modeled_knowledge_sdk.erd.write(["docs/data_profiles/joins.json", "docs/joins/joins.json"], "reviews/gate1-design/round-<n>", decisions="reviews/decisions.yaml", root=".")`
   (leave out `decisions` and `root` when `reviews/decisions.yaml` does not exist yet). Joins already confirmed or rejected at an earlier Gate 1 are drawn that way; the rest show as not reviewed.
   It writes `erd.html` (interactive, self-contained) and `erd.md` (Mermaid). It refuses files that fail the checks: report that as blocked, naming the file and problem, and do not edit sessions 04 or 22's files. Do not draw a diagram by hand.
3. Write `reviews/gate1-design/round-<n>/README.md`: what was found, with one anchored section per question (the evidence, numbers and queries). Put the content of `erd.md` in a section `## Joins` (anchor `joins`) and link `erd.html` there for the measures and SQL behind each edge. Add a section `## Data quality budget` (anchor `data-quality-budget`): each `warn` and `drop` expectation with the rows it fails today, and the totals (failed = warn + drop rows, dropped = drop rows). Say that the owner can make these a hard limit on the pipeline wave by setting `build.pipeline_budget: {max_failed_records: <failed>, max_dropped_records: <dropped>}` in `project.yaml` and rerunning `wtw-agentic-de init` before `continue`; without it the counts are reported, not enforced.
4. **Precedents** (when `docs/research/06_precedents.md` exists). For each precedent, mark every condition holds / doesn't hold / unknown, citing any d1-d3 evidence (source scope from session 20, control profiling from 21, data profiles from 04 and 22, domain context, the request); no citation = unknown. Verdict: carry over (all hold), doesn't apply (one doesn't hold), adapt (answer needs a change), owner check (any unknown, or line of business unknown). Use `genie_ontology_modeled_knowledge_sdk.precedents.pick_gate1(items)` to order and cap: at most 8 individual `choice` questions id `precedent_<project>_<decision_id>` (options `carry_over`, `change`, `not_applicable`, plus `note`), chosen in order: adapt items, then unknown conditions, then `line_of_business` before `general`. The rest go into up to three `confirm_list` questions: `precedents_carry_over`, `precedents_not_applicable`, `precedents_owner_check`, each item with its reason. Add a `## Precedents` section to the Gate 1 README listing the applicable lessons. Recorded decisions from these questions carry `precedent: {project, decision_id}`.
5. Write `reviews/gate1-design/round-<n>/questions.yaml`:
   * a `confirm_list` `source_table_scope` with every proposed table (`recommended` from session 20);
   * a `confirm_list` `cross_system_joins` with one item per `cross_system` join in `docs/joins/joins.json` (`value`: the join `id`; `recommended`: `include` when the design uses it, `exclude` otherwise; `reason`: the keys and orphan rate, and the `resolution` for a `many_to_many` join), evidence `#joins`;
   * a `finding` for each `failed` join (its `reason`, `recommended: accept` when the design avoids it), evidence `#joins`;
   * a `choice` for each definition that changes the numbers, with `options`, `recommended` and `affects`;
   * Draft `rationale`, `depends_on` and `scope` on every `choice` and `free_text` question, next to `recommended`. `rationale`: why the answer is right, 1-2 sentences. `depends_on`: conditions about this book of business that make the rationale true (observable, in business-data terms, no table/column/catalog names; may be empty). `scope`: `general` | `line_of_business` | `project` (default `line_of_business`). Owners accept or correct them;
   * a `data_gap` for each missing piece of data (owner from the source system, `request` saying exactly what is needed), including each PDF control whose `docs/reconciliation/controls/<name>_extraction.md` says `fail` (owner: the control's owner; `request`: the failed statements and checks from that report; options `provided` (corrected statements, or the control in CSV), `proceed_without` (reconcile on the statements that passed), `later`);
   * glossary (README section `## Glossary`, anchor `glossary`, with the dry-run table from `shared_terms.md` and the overrides): a `choice` per `differs` row, id `genie_ontology_modeled_knowledge_sdk.glossary.question_id(term)`, options `use_shared_page` (recommended: keep the page's wording, link to it), `update_shared_page` (rewrite the page's Definition with the glossary's), `override_in_project` (a project page with the glossary's wording), each with a `changes` entry of kind `none` (the Pages session applies it); a `confirm_list` `glossary_overrides` with one item per override (`recommended: include`); a `finding` per row of `glossary_conflicts.md` (`recommended: accept`, the owner definition stays). A failed dry run (exit 1 or 2) is a `data_gap` naming the error, not a blocker;
    * `evidence` anchors that exist in the README;
   * a `changes` entry for each `finding`'s `fix` and for each `choice` option that would change the design (kind `pipeline` with what to change and the tables, or `none` for the option the design already uses). An answer with a change reruns this session for another Gate 1 round, even when approved.
6. Validate the sheet against the schema and list it in the session summary.

## Acceptance Criteria
- [ ] `pipeline_design.md` covers every included table and every authoritative control.
- [ ] `questions.yaml` validates against the schema with every answer and sign-off field `null`.
- [ ] Every `choice` and `free_text` question has `rationale`, `depends_on` and `scope`.
- [ ] Every question's `evidence` anchor exists in the round's README.
- [ ] The round folder has `erd.html` and `erd.md` generated from both joins files, and `cross_system_joins` lists every cross-system join.
- [ ] Round 2+: every previous answer is reflected in the design, and the README says how.
- [ ] Round 2+: the previous round is in the ledger and every requested Gate 1 entry has a `resolution`.
- [ ] Precedents: when `docs/research/06_precedents.md` exists, every precedent has a verdict, up to 8 `precedent_*` choice questions, and the README has `## Precedents` listing the applicable lessons.
- [ ] The round folder has `shared_terms.md`, and `questions.yaml` has one `shared_glossary_wording_<term>` choice per `differs` row and `glossary_overrides` when the project overrides a term.

## Owned Paths
- `docs/design/pipeline_design.md`
- `docs/design/pipeline/**`
- `reviews/gate1-design/**`
- `reviews/decisions.yaml` (round 2+: record the previous round, set resolutions)

## Dependencies
- Session 04: `docs/data_profiles/`.
- Session 22: `docs/joins/join_proofs.md`.
