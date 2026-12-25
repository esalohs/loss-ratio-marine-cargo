# UC Pages results (wave 4, session 07)

Build run 704719560704888, branch genie-build-development-v4 (head 1fa23c79c55d). SDK 0.1.16 (installed wheel). Live upsert on 2026-12-25 with `domain_id` = `domains/2f580409-90c9-411e-a608-cec1651846a2` (sdk_config.json `pages_domain_id`), `status="DRAFT"`, `writer` = `loss_ratio_marine_cargo@genie-build-development-v4:1fa23c7`, `recorded_ids` = empty set.

All Pages are DRAFT. Builds never publish: only `wtw-agentic-de promote` does. No domain or subdomain was created; the subdomain column is the term's subdomain from `docs/semantics/` (all Pages sit in the project domain).

## Notes from `glossary.domain_terms('.')`

* Claim, Client, Movement, Participation, Policy, Reserve: shared terms, context for the build only, not Pages (`docs/glossary/shared/`).
* No `docs/glossary/project/` and no `docs/context/glossary_candidates/` exist, so all 26 terms come from `docs/semantics/`; no owner definition applied.

## Pages

| Term | Action | Page id | Status | Domain / subdomain | Error |
|---|---|---|---|---|---|
| Allocated Claims Expenses | created | f489267e-9a39-43b9-8e5e-f0a24c4ce26c | DRAFT | marine_cargo_loss_ratio / claims | |
| Claim Count | created | 05313ae2-14b4-4dc3-ab09-2d677fbc1a09 | DRAFT | marine_cargo_loss_ratio / claims | |
| Claim Status | created | ceaf74cc-ba10-4426-ab07-83867ee8f28c | DRAFT | marine_cargo_loss_ratio / claims | |
| Class of Business | created | e354b627-d290-469c-9be9-9bdeb79f14b8 | DRAFT | marine_cargo_loss_ratio / underwriting | |
| Declaration | created | fa0221db-0b06-4871-8464-0aa17501d088 | DRAFT | marine_cargo_loss_ratio / underwriting | |
| Deposit Premium | created | 5e13eb74-bb89-4d6f-9be9-45a4682cc596 | DRAFT | marine_cargo_loss_ratio / underwriting | |
| Earned Premium | created | 99e4d660-4490-489f-a907-85312a346f0d | DRAFT | marine_cargo_loss_ratio / underwriting | |
| General Average | created | 6a7a922a-1738-4254-b980-2328f56e1576 | DRAFT | marine_cargo_loss_ratio / claims | |
| Gross Incurred Loss Ratio | created | cc0f79b8-18b1-427f-8463-fa0e6289cb64 | DRAFT | marine_cargo_loss_ratio / claims | |
| Gross Written Premium | created | 219e419b-0cd9-4743-b6e4-67001b2031b5 | DRAFT | marine_cargo_loss_ratio / underwriting | |
| Hull and Machinery | created | d1bb3895-de41-4d86-a99c-f7c847a7cd13 | DRAFT | marine_cargo_loss_ratio / underwriting | |
| IBNR | created | 6251b240-a8f3-4364-a172-2063446670df | DRAFT | marine_cargo_loss_ratio / claims | |
| Immature Underwriting Year | created | 62a2aa72-2758-4d7e-918f-b0abb550fdc7 | DRAFT | marine_cargo_loss_ratio / underwriting | |
| Incurred Losses | created | d0ddfc00-3ed1-417c-aff5-f5c34991b6e0 | DRAFT | marine_cargo_loss_ratio / claims | |
| Marine Cargo Insurance | created | d3dabfd8-c268-4535-b83e-f11f12ae2bc4 | DRAFT | marine_cargo_loss_ratio / underwriting | |
| Marine Liability | created | 694a8257-f764-4927-9d32-b5fc2b74d398 | DRAFT | marine_cargo_loss_ratio / underwriting | |
| Open Cover | created | 09edea0d-2da5-4930-8e35-47be913be495 | DRAFT | marine_cargo_loss_ratio / underwriting | |
| Paid Loss Ratio | created | 8a39a3e0-2e6b-4d4b-bda0-7315a2bbf9a8 | DRAFT | marine_cargo_loss_ratio / claims | |
| Paid Losses | created | 13c6b900-85f8-4e5b-bfa4-171cfb8a2a98 | DRAFT | marine_cargo_loss_ratio / claims | |
| Particular Average | created | bcd6edd1-ab82-46c7-993b-b52053832666 | DRAFT | marine_cargo_loss_ratio / claims | |
| Recoveries | created | 6a8c1209-e8c9-4909-b66c-29c7b5ffe0bf | DRAFT | marine_cargo_loss_ratio / claims | |
| Reporting Currency | created | 3cadbaf1-ece1-4066-9076-c458a14b0232 | DRAFT | marine_cargo_loss_ratio / underwriting | |
| Salvage | created | 7f4cad3c-ef4a-4525-bd1e-fb5efb3706a4 | DRAFT | marine_cargo_loss_ratio / claims | |
| Single Voyage Policy | created | 422bbb91-52fb-4a6f-8fad-251f379e4241 | DRAFT | marine_cargo_loss_ratio / underwriting | |
| Subrogation | created | 478e1410-501b-48cf-8b1b-ad3043dcf4c2 | DRAFT | marine_cargo_loss_ratio / claims | |
| Underwriting Year | created | 51478331-634e-417e-9817-d16dfeac5027 | DRAFT | marine_cargo_loss_ratio / underwriting | |

Totals: 26 created, 0 updated, 0 unchanged, 0 skipped, 0 errors.

## Recording

`destroy.record_created('.', 'page', created_ids(results), ws, by='uc_pages', scope='project')` recorded all 26 created ids in `docs/resources/created.json` with no error; `recorded_page_ids('.')` now returns 26 ids.

## Verification

Read back each of the 26 Pages with `RestPagesClient.get_page`: every Page has `state` DRAFT, `domain` = `domains/2f580409-90c9-411e-a608-cec1651846a2`, and its body carries the writer stamp. No shared term was created as a Page.

## Tuning additions (wave 10, session 14, tuning plan 03 action 8)

Live upsert on 2026-12-25 of the new term file `docs/semantics/data_quality_exceptions.md` only, with the same `domain_id`, `status="DRAFT"`, `writer` = `loss_ratio_marine_cargo@genie-build-development-v4:f460a36`, `recorded_ids` = the 26 recorded ids. Dry run first: 1 create, no collisions.

| Term | Action | Page id | Status | Domain / subdomain | Error |
|---|---|---|---|---|---|
| Data Quality Exceptions (Excluded and Flagged Records) | created | f6e4899f-f511-4d1f-95ce-24c5b2e893fb | DRAFT | marine_cargo_loss_ratio / data_quality_controls | |

Recorded with `destroy.record_created('.', 'page', [...], ws, by='tuning_iteration_03', scope='project')`; `recorded_page_ids('.')` now returns 27 ids. Read back: `state` DRAFT, project domain, writer stamp present. Totals for the build: 27 created.
