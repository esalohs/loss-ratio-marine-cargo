# UC Pages dry run: marine_cargo_loss_ratio

Session 07 (wave 4), build run 805753520535037, 2026-12-23. SDK `genie_ontology_modeled_knowledge_sdk` 0.1.14 (installed wheel).

`terms, notes = glossary.domain_terms('.')` returned 23 project terms (31 in `docs/semantics/` minus 8 shared terms published in the shared domain; `docs/context/glossary_candidates/` does not exist). No Gate 1 `shared_glossary_wording` answers, so no `override_in_project` terms were added.

`upsert_pages(terms, RestPagesClient(ws), domain_id=<pages_domain_id>, dry_run=True, status="DRAFT")`:

* Planned creates: 23
* Planned updates: 0
* Unchanged: 0

| Term | Planned action | Status | Note |
|---|---|---|---|
| Claim Count | create | DRAFT | |
| Conveyance | create | DRAFT | same name in 2 other domains |
| Declaration | create | DRAFT | same name in 1 other domain |
| Deposit Premium | create | DRAFT | same name in 4 other domains |
| Earned Premium | create | DRAFT | same name in 5 other domains |
| Final Adjusted Premium | create | DRAFT | |
| General Average | create | DRAFT | same name in 4 other domains |
| Gross Incurred Loss | create | DRAFT | |
| Gross Loss Ratio | create | DRAFT | same name in 2 other domains |
| Gross Written Premium | create | DRAFT | same name in 2 other domains |
| Incurred Loss | create | DRAFT | same name in 4 other domains |
| Loss Ratio | create | DRAFT | same name in 4 other domains |
| Net Incurred Loss | create | DRAFT | same name in 2 other domains |
| Net Loss Ratio | create | DRAFT | same name in 4 other domains |
| Open Cover | create | DRAFT | same name in 4 other domains |
| Paid Loss | create | DRAFT | same name in 4 other domains |
| Paid Loss Ratio | create | DRAFT | same name in 4 other domains |
| Particular Average | create | DRAFT | same name in 3 other domains |
| Recoveries | create | DRAFT | same name in 3 other domains |
| Reporting Currency | create | DRAFT | |
| Salvage | create | DRAFT | same name in 2 other domains |
| Subrogation | create | DRAFT | same name in 2 other domains |
| Underwriting Year | create | DRAFT | same name in 4 other domains |

"Same name in other domains" is the SDK's `collision_other_domain` note: pages with the same display name exist in other Discover domains. They are not touched; this project's page is created in its own domain.
