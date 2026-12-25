# Session 07: UC Pages Registration

## Scope
Write the `marine_cargo_loss_ratio` glossary as draft UC Pages. Parse the terms, run a dry-run upsert, then do the live upsert. Pages are published only by `wtw-agentic-de promote` (0.1.16). Associate pages with the domain/subdomain when one exists, and record the results in `docs/pages/`. This session runs in parallel with session 08 and does not deploy.

## Context
* Skill: the platform `discover-pages` skill covers the Pages API. The SDK wraps it.
* SDK functions (`genie_ontology_modeled_knowledge_sdk.pages`): `parse_glossary(dir)`, `to_page_payload(term, domain_id=None)`, `upsert_pages(terms, client, dry_run=True, writer=None, recorded_ids=None)`, `build_writer('.')`, `recorded_page_ids('.')`, `PagesClient`, `RestPagesClient(ws)`. `genie_ontology_modeled_knowledge_sdk.glossary.domain_terms('.')` returns the merged terms for this domain and notes.
* Inputs: the owner glossary `docs/glossary/` (written by `init` from `project.yaml` `glossary`: `shared/` and `project/`), `docs/semantics/` (session 02) and `docs/context/glossary_candidates/` (session 03, may be absent). Precedence: owner glossary, then `docs/semantics/`, then the candidates. An owner definition is never reworded; research only fills Business context, Data usage, synonyms and sources. `domain_terms` applies these rules and leaves out the shared terms. `docs/research/05_domain_subdomain_proposal.md` gives the domain structure. `docs/registration/registration_results.md` lists the registered metric views to link from Data usage.
* Shared terms (`docs/glossary/shared/`: the client glossary and `scope: shared` project terms) are context for this build only. They are never published as Pages, neither in a shared domain nor in this project's domain, also when research or a candidate defines them. A project Page may mention a shared term in its text but does not define it. Do not run `wtw-agentic-de shared-glossary` (it does nothing since 0.1.16).
* Prerequisite (wave `manual_prereqs`): `sdk_config.json` `pages_domain_id`, an existing Discover domain the owner controls. Without it, run the dry run only and end `pass` with "publishing deferred" in `pages_results.md`.
* Every upsert (dry run and live) passes `domain_id` = `pages_domain_id`, `status="DRAFT"`, `writer=build_writer('.')` (the `<project>@<branch>:<commit>` stamp) and `recorded_ids=recorded_page_ids('.')` (the Pages `docs/resources/created.json` records as this project's). A Page is this project's by record, not by title: its stamp names this project, or the record lists it. Builds write drafts only: `pages_status` is ignored since 0.1.16, and `upsert_pages` refuses `PUBLISHED` outside promote. Never call `publish_page_state` or `publish-pages` without `--dry-run`.
* Skipped terms are expected, not errors: `published` (a published Page; only promote changes it), `other_writer: <stamp>` (a draft another branch of this project wrote) and `exists_not_owned` (a Page with the term's title that this project did not create: made by hand or by another project; never change it, and do not rename the term to get around it). List them in `pages_results.md` with the reason; Gate 3 shows them.
* Approvals: creating and updating pages in that domain is approved in the session's `authorizations`. Creating domains is opt-in (design decision 2). Propose them in `docs/pages/domain_proposal.md`, but do not create a domain unless the prompt approves it.

## Tasks
1. Run `terms, notes = domain_terms('.')` and keep the notes for `pages_results.md`. Do not add terms to `terms`: shared terms are left out on purpose.
2. Run `upsert_pages(terms, RestPagesClient(ws), dry_run=True, domain_id=..., writer=build_writer('.'), recorded_ids=recorded_page_ids('.'))` and write the planned creates, updates and skips to `docs/pages/pages_dry_run.md`. If `build_writer` returns None (no Git or no `project.name`), stop with `fail`.
3. Only when `pages_domain_id` is set: run the live upsert with that `domain_id`, `status="DRAFT"` and the same `writer` and `recorded_ids`. Otherwise skip to task 4 and record "publishing deferred".
4. Write `docs/pages/pages_results.md` with one row per term: term, action (created, updated, unchanged or skipped), page id, domain/subdomain, error (for a skip: its reason). Record the pages task 3 created, for `destroy`: `destroy.record_created('.', 'page', created_ids(results), ws, by='uc_pages', scope='project')` (from `genie_ontology_modeled_knowledge_sdk`; it writes `docs/resources/created.json`; updated and unchanged pages are not recorded; report any returned error in the notes).

## Acceptance Criteria
- [ ] `pages_results.md` has one row per merged term with page id and status, and no row has an error (a `published`, `other_writer` or `exists_not_owned` skip is not an error); or it says "publishing deferred" after a clean dry run.
- [ ] No Page was created as or set to PUBLISHED by this session.
- [ ] No owner glossary definition was reworded on any page, and no page was created or updated for a term in `docs/glossary/shared/`.
- [ ] No domain was created without an approval.
- [ ] Page ids are recorded for the tuning stage.

## Owned Paths
- `docs/pages/**`
- `docs/resources/created.json`

## Dependencies
- `init`: `docs/glossary/`. Sessions 02 and 03: glossary files. Session 06: registered metric views.
