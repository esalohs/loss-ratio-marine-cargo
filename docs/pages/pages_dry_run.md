# UC Pages dry run (wave 4, session 07)

Build run 704719560704888, branch genie-build-development-v4 (head 1fa23c79c55d). SDK `genie_ontology_modeled_knowledge_sdk` 0.1.16 (installed wheel).

Call: `upsert_pages(terms, RestPagesClient(ws), dry_run=True, domain_id=<sdk_config.json pages_domain_id>, status="DRAFT", writer=build_writer('.'), recorded_ids=recorded_page_ids('.'))`

* `domain_id`: `domains/2f580409-90c9-411e-a608-cec1651846a2`
* `writer`: `loss_ratio_marine_cargo@genie-build-development-v4:1fa23c7`
* `recorded_ids`: empty (no Page in `docs/resources/created.json` before this run)
* Terms: 26 from `glossary.domain_terms('.')`; 6 shared terms left out (Claim, Client, Movement, Participation, Policy, Reserve)

Planned: 26 creates, 0 updates, 0 skips. `collision_other_domain` means Pages with the same title exist in other domains; they are not this domain's and are not changed.

| Term | Planned action | Subdomain | Note |
|---|---|---|---|
| Allocated Claims Expenses | created | claims |  |
| Claim Count | created | claims |  |
| Claim Status | created | claims | collision_other_domain: 4 same-title Page(s) in other domains |
| Class of Business | created | underwriting |  |
| Declaration | created | underwriting | collision_other_domain: 1 same-title Page(s) in other domains |
| Deposit Premium | created | underwriting | collision_other_domain: 4 same-title Page(s) in other domains |
| Earned Premium | created | underwriting | collision_other_domain: 4 same-title Page(s) in other domains |
| General Average | created | claims | collision_other_domain: 4 same-title Page(s) in other domains |
| Gross Incurred Loss Ratio | created | claims |  |
| Gross Written Premium | created | underwriting | collision_other_domain: 2 same-title Page(s) in other domains |
| Hull and Machinery | created | underwriting |  |
| IBNR | created | claims | collision_other_domain: 1 same-title Page(s) in other domains |
| Immature Underwriting Year | created | underwriting |  |
| Incurred Losses | created | claims |  |
| Marine Cargo Insurance | created | underwriting |  |
| Marine Liability | created | underwriting |  |
| Open Cover | created | underwriting | collision_other_domain: 4 same-title Page(s) in other domains |
| Paid Loss Ratio | created | claims | collision_other_domain: 4 same-title Page(s) in other domains |
| Paid Losses | created | claims |  |
| Particular Average | created | claims | collision_other_domain: 3 same-title Page(s) in other domains |
| Recoveries | created | claims | collision_other_domain: 3 same-title Page(s) in other domains |
| Reporting Currency | created | underwriting |  |
| Salvage | created | claims | collision_other_domain: 2 same-title Page(s) in other domains |
| Single Voyage Policy | created | underwriting |  |
| Subrogation | created | claims | collision_other_domain: 2 same-title Page(s) in other domains |
| Underwriting Year | created | underwriting | collision_other_domain: 4 same-title Page(s) in other domains |
