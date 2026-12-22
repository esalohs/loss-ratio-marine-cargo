# Session 02: Domain Research & Glossary

## Scope
Research the `marine_cargo_loss_ratio` domain on the public web and write cited research documents plus glossary term files. This session runs in parallel with sessions 03 and 04.

## Context
* Skill: load the `ontology-domain-research` Genie Code skill by name (not in your skill list: end blocked naming `wtw-agentic-de install-skills`; never read it from an SDK checkout) and follow its search budget, stop rules and output contracts.
* Inputs: `sdk_config.json` (`domain_name`, `domain_context`, source tables), `docs/inputs_report.md` (expanded table list). Read table metadata only; no data scans.
* Glossary term contract (`docs/semantics/<term>.md`): front matter `term`, `synonyms`, `domain`, `subdomain`, `related_terms`, `sources`; body sections Definition, Business context, Data usage. Check parsing with `genie_ontology_modeled_knowledge_sdk.pages.parse_glossary('docs/semantics')`.
* Owner glossary: `docs/glossary/shared/` and `docs/glossary/project/` (written by `init` from `project.yaml` `glossary`; the client glossary ships with the SDK). These definitions win over web research. Read them first and never reword them. For an owner term, write a `docs/semantics/` file only to add Business context (business use), Data usage, synonyms or sources, and copy the owner's Definition verbatim. Research defines only the terms the owners have not.
* Do not write `docs/context/**` (session 03), `docs/data_profiles/**` (session 04) or `docs/glossary/**` (generated).

## Tasks
1. Plan the searches per the skill (at most 10).
2. Write `docs/research/01_terminology.md`, `02_kpi_definitions.md` (formulas: numerator, denominator, grain, period), `03_regulatory_context.md`, `04_benchmarks.md`, and `05_domain_subdomain_proposal.md` (proposed subdomains, which source tables and KPIs belong to each).
3. Write one glossary term file per core term and KPI in `docs/semantics/`.
4. Run `parse_glossary` on `docs/semantics/` and fix every file it rejects.
5. **Precedents (data engineering only; skip when data engineering is off).** Read every `<precedents_lessons_dir>/*/LESSONS.md` except this project's, and published (never draft) `Decisions: *` Pages in `shared_domain_id` (a parent-domain listing also returns its subdomains' Pages) plus `precedents_page_domains`, skipping this project's own Page. Drop `project`-scope items (everything in a Page's final "Project-specific decisions (not proposed to other projects)" section parses as `project` scope); `line_of_business` items need equal `line_of_business` values (missing on either side = `unknown`, kept). Owner glossary and `pinned_decisions` always win; precedents are never client rules. Use `genie_ontology_modeled_knowledge_sdk.precedents.parse_decisions_page(body)` to parse each Page and `eligible(precedent, line_of_business, page_line_of_business)` to filter (this project's `sdk_config.json` `line_of_business`, and the Page's `line_of_business` from the parse; it returns `(ok, reason)`). Write `docs/research/06_precedents.md`: each precedent (project, decision_id, question, answer, rationale, conditions, scope) and the lessons that apply.

## Acceptance Criteria
- [ ] Research docs 01-05 exist and each cites at least one URL.
- [ ] `parse_glossary('docs/semantics')` parses every term file.
- [ ] No workspace-specific identifiers in any file.
- [ ] Every `docs/semantics/` term that is also in `docs/glossary/` has the owner's Definition, unchanged.
- [ ] Data engineering on: `docs/research/06_precedents.md` lists every eligible precedent and lesson, or says none were found.

## Owned Paths
- `docs/research/**`
- `docs/semantics/**`

## Dependencies
- Session 01: `docs/inputs_report.md`.
