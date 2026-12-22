# Session 07: UC Pages Registration

## Scope
Publish the `marine_cargo_loss_ratio` glossary as UC Pages. Parse the terms, run a dry-run upsert, then do the live upsert. Associate pages with the domain/subdomain when one exists, and record the results in `docs/pages/`. This session runs in parallel with session 08 and does not deploy.

## Context
* Skill: the platform `discover-pages` skill covers the Pages API. The SDK wraps it.
* SDK functions (`genie_ontology_modeled_knowledge_sdk.pages`): `parse_glossary(dir)`, `to_page_payload(term, domain_id=None)`, `upsert_pages(terms, client, dry_run=True)`, `PagesClient`, `RestPagesClient(ws)`. `genie_ontology_modeled_knowledge_sdk.glossary.domain_terms('.')` returns the merged terms for this domain and notes.
* Inputs: the owner glossary `docs/glossary/` (written by `init` from `project.yaml` `glossary`: `shared/` and `project/`), `docs/semantics/` (session 02) and `docs/context/glossary_candidates/` (session 03, may be absent). Precedence: owner glossary, then `docs/semantics/`, then the candidates. An owner definition is never reworded; research only fills Business context, Data usage, synonyms and sources. `domain_terms` applies these rules and leaves out the shared terms. `docs/research/05_domain_subdomain_proposal.md` gives the domain structure. `docs/registration/registration_results.md` lists the registered metric views to link from Data usage.
* Shared terms (`docs/glossary/shared/`) are published once, in the shared domain (`project.yaml` `glossary.shared_domain`, default the parent of `pages_domain`), by `wtw-agentic-de shared-glossary`. It reuses a page already there, creates a missing one, and never rewrites a page whose definition differs, unless the owner chose `update_shared_page` for that term at Gate 1 (`reviews/decisions.yaml` question `shared_glossary_wording`): pass `--update <term>` for each such term.
* Prerequisite (wave `manual_prereqs`): `sdk_config.json` `pages_domain_id`, an existing Discover domain the owner controls. Without it, run the dry run only and end `pass` with "publishing deferred" in `pages_results.md`.
* Live upserts always pass `domain_id` = `pages_domain_id` and `status=DRAFT`, unless `sdk_config.json` `pages_status` says otherwise.
* Approvals: creating and updating pages in that domain is approved in the session's `authorizations`. Creating domains is opt-in (design decision 2). Propose them in `docs/pages/domain_proposal.md`, but do not create a domain unless the prompt approves it.

## Tasks
1. Run `terms, notes = domain_terms('.')` and keep the notes for `pages_results.md`. For each shared term answered `override_in_project` at Gate 1, add its `docs/glossary/shared/` term to `terms` (a project page with the glossary's wording; the shared page stays) and leave it out of task 5 (`use_shared_page`, the default, links to the shared page).
2. Run `upsert_pages(terms, RestPagesClient(ws), dry_run=True)` and write the planned creates and updates to `docs/pages/pages_dry_run.md`.
3. Only when `pages_domain_id` is set: run the live upsert with that `domain_id` and the configured status (default `DRAFT`). Otherwise skip to task 4 and record "publishing deferred".
4. Write `docs/pages/pages_results.md` with one row per term: term, action (created, updated or unchanged), page id, domain/subdomain, error.
5. Run `wtw-agentic-de shared-glossary` (add `--update <term>` per Gate 1 `update_shared_page` answer). It writes `docs/pages/shared_terms.md` and `.json`. A `differs` row is not an error: the shared page keeps its wording, and the row is reported in `pages_results.md` notes. Exit code 1 (a term failed) fails this session.

## Acceptance Criteria
- [ ] `pages_results.md` has one row per merged term with page id and status, and no row has an error; or it says "publishing deferred" after a clean dry run.
- [ ] `docs/pages/shared_terms.md` exists and has no `error` row; no owner glossary definition was reworded on any page (shared or domain).
- [ ] No domain was created without an approval.
- [ ] Page ids are recorded for the tuning stage.

## Owned Paths
- `docs/pages/**`

## Dependencies
- `init`: `docs/glossary/`. Sessions 02 and 03: glossary files. Session 06: registered metric views. Gate 1: `shared_glossary_wording` answers.
