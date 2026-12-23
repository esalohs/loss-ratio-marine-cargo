# UC Pages results: marine_cargo_loss_ratio

Session 07 (wave 4), build run 805753520535037, 2026-12-23. SDK 0.1.14.

Live upsert with `domain_id` = `sdk_config.json` `pages_domain_id` (`domains/2f580409-90c9-411e-a608-cec1651846a2`) and status `DRAFT` (no `pages_status` set). No subdomains exist, so every page is in the domain itself. 23 created, 0 updated, 0 unchanged, 0 errors. A re-run dry run afterwards reported all 23 `unchanged`.

| Term | Action | Page id | Status | Domain/subdomain | Error |
|---|---|---|---|---|---|
| Claim Count | created | 28a39157-5d4a-4da8-b78c-032490515040 | DRAFT | marine_cargo_loss_ratio | |
| Conveyance | created | 9bdbeb20-6afd-46eb-8371-4d5b8a573815 | DRAFT | marine_cargo_loss_ratio | |
| Declaration | created | 7a6b75e3-0abd-4b4f-8538-dad106b7da0a | DRAFT | marine_cargo_loss_ratio | |
| Deposit Premium | created | 6a702d9d-956d-431d-a423-5c4dbf390c27 | DRAFT | marine_cargo_loss_ratio | |
| Earned Premium | created | e0e455c0-2c18-4d87-b48e-ac9b6ccc253f | DRAFT | marine_cargo_loss_ratio | |
| Final Adjusted Premium | created | 1feb3754-96c6-47f4-84a7-be771656aeaa | DRAFT | marine_cargo_loss_ratio | |
| General Average | created | 0f49af4f-c943-4d16-8d6c-a86e85a5fd4c | DRAFT | marine_cargo_loss_ratio | |
| Gross Incurred Loss | created | dcac17d9-a971-431a-86a4-41f768456c8b | DRAFT | marine_cargo_loss_ratio | |
| Gross Loss Ratio | created | 0bde29ad-802c-4a84-be3e-bf6690cd7793 | DRAFT | marine_cargo_loss_ratio | |
| Gross Written Premium | created | 1324dcfa-23a6-4b63-8211-dc37a9580d89 | DRAFT | marine_cargo_loss_ratio | |
| Incurred Loss | created | 4320f322-72a5-4f34-8e5d-eeb802893078 | DRAFT | marine_cargo_loss_ratio | |
| Loss Ratio | created | d0d63bd9-7789-4356-8dc6-e7df105844de | DRAFT | marine_cargo_loss_ratio | |
| Net Incurred Loss | created | e9b2db7b-5a2a-4c20-b926-ba148af6549c | DRAFT | marine_cargo_loss_ratio | |
| Net Loss Ratio | created | 4478107c-93f4-460b-9134-ffa35ff5e766 | DRAFT | marine_cargo_loss_ratio | |
| Open Cover | created | 4c937e38-3261-4499-bcd2-6a699f38a507 | DRAFT | marine_cargo_loss_ratio | |
| Paid Loss | created | 1888aa82-ab3d-4a88-a604-4691815464dd | DRAFT | marine_cargo_loss_ratio | |
| Paid Loss Ratio | created | fe777de2-9a47-4024-8359-5bcc1f634e68 | DRAFT | marine_cargo_loss_ratio | |
| Particular Average | created | a632d4f0-25e0-406b-9267-78c668db11c9 | DRAFT | marine_cargo_loss_ratio | |
| Recoveries | created | 1f642133-c67d-4822-8515-aecc88697552 | DRAFT | marine_cargo_loss_ratio | |
| Reporting Currency | created | 1d425619-ef77-42da-bed8-ed7bf2ad8f1d | DRAFT | marine_cargo_loss_ratio | |
| Salvage | created | eca34911-3fc7-4f11-95ff-b477bfaac021 | DRAFT | marine_cargo_loss_ratio | |
| Subrogation | created | ff235167-a86e-463f-a424-5bebaa979abb | DRAFT | marine_cargo_loss_ratio | |
| Underwriting Year | created | 3aeaa12e-8be1-4199-9dc7-595efa600ec1 | DRAFT | marine_cargo_loss_ratio | |

## Shared terms

`wtw-agentic-de shared-glossary` (no `--update`: Gate 1 has no `shared_glossary_wording` answers) published the 16 terms of `docs/glossary/shared/` in the shared domain `domains/c1589a62-5933-4abc-a8f6-b9396d370725` (parent of `pages_domain_id`; `shared_domain_id` is not set): 16 created as DRAFT, 0 reused, 0 updated, 0 differs, 0 errors. See `shared_terms.md` / `shared_terms.json` for page ids. A follow-up dry run reported reuse 16, differs 0, so the shared pages carry the owner glossary wording unchanged.

## Notes

* `domain_terms` notes: Claim, Client, Loss, Movement, Participation, Policy, Reserve and Settlement are shared terms, published in the shared domain, not this one. Their `docs/semantics/` overlays (cargo Business context) are therefore not on a project page; the shared pages use the owner wording only.
* No `override_in_project` or `update_shared_page` answers at Gate 1.
* `docs/context/glossary_candidates/` does not exist (session 03 wrote no candidates).
* 19 of the 23 terms have same-name pages in other Discover domains (`collision_other_domain`); none were touched.
* The project domain also holds two pages not created by this session (`Decisions: seed_cargo_demo`, `Decisions: seed_draft_demo`); they were not touched.
* Page Data usage lists source tables from `docs/semantics/`; the registered metric views (claims, client_statement, policy_loss_ratio per `docs/registration/registration_results.md`) are not linked from the page bodies by the SDK.
* No domain or subdomain was created (`docs/research/05_domain_subdomain_proposal.md` subdomains remain a proposal).
