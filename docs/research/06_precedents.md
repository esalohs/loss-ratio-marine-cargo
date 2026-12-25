# 06 Precedents — marine_cargo_loss_ratio

## Summary
Precedents are decisions and lessons from earlier projects. They are proposals for the owner, never client rules: this project's owner glossary, domain context and pinned decisions (none) win. This project has no `line_of_business` configured, so every line-of-business-scoped precedent below is marked "line of business unknown: owner check".

## Sources read
* Lessons directory (configured `precedents_lessons_dir`): empty, no `LESSONS.md`. No lessons found.
* Decisions pages in the configured Pages domain: 2 pages. One is a draft and was skipped. One published page was parsed: "Decisions: seed_cargo_demo" (project seed_cargo_demo, SDK 0.1.14, line of business marine_cargo, updated 2026-12-22).
* No shared domain or extra precedent page domains are configured.

## Eligible precedents
| key | scope | question | precedent answer | rationale | depends_on | eligibility | fit with this project |
|---|---|---|---|---|---|---|---|
| earned_premium_denominator | general | Is the loss ratio denominator earned or written premium? | Earned premium | Loss ratio compares losses with premium for cover actually provided | - | eligible | Agrees with the domain context (earned premium). Carried as supporting evidence. |
| net_of_reinsurance | line_of_business | Gross or net of reinsurance? | Net of reinsurance, gross kept as a separate measure | Cargo results managed net; gross needed for broker reporting | premium and claims recorded both gross and net | eligible, line of business unknown: owner check | Conflicts with the request (gross). Not carried over; the gross basis in the domain context wins. |
| ibnr_excluded | line_of_business | Include IBNR? | Paid plus case reserves only; IBNR excluded until an actuarial feed exists | No reliable IBNR at policy level for cargo | claims data has no IBNR amounts | eligible, line of business unknown: owner check | Agrees with the domain context (exclude IBNR). No IBNR column found in the source metadata. |
| currency_conversion | general | How are currencies converted? | To the reporting currency at month-end rates | Policies written in several currencies | more than one currency; month-end rates available | eligible | Differs from the domain context (single fixed USD rate per currency), which wins. Not carried over. |

## Ineligible precedents
| key | scope | reason |
|---|---|---|
| fiscal_year_start | project | Project-scoped decisions are never proposed to another project. |

## Lessons
None found (lessons directory is empty).
