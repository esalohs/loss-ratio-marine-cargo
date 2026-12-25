# Session 02 — Domain research (wave d1)

* run_id: 909590391155733
* branch: genie-build-development-v4 (checked; head 5b5fd656dde8dc413661a55f83884a06be35938b)
* mode: edit
* status: pass
* SDK: installed from the 0.1.16 wheel; `__version__` = 0.1.16
* Skill: UC skill not loadable; followed the bundle fallback SKILL.md and the `ontology-domain-research` user skill.

## What was done
* Web research: 7 searches of the 10 allowed (terminology, KPI formulas, regulatory, benchmarks, cargo/hull earning and immaturity, hull and liability benchmarks, ALAE/IBNR/Solvency II line).
* Wrote research docs `docs/research/01_terminology.md`, `02_kpi_definitions.md`, `03_regulatory_context.md`, `04_benchmarks.md`, `05_domain_subdomain_proposal.md`, `06_precedents.md` (file names per plan 02).
* Wrote 32 glossary term files in `docs/semantics/` with `pages.write_terms` (26 research terms, 6 owner overlays: Claim, Client, Movement, Participation, Policy, Reserve).
* Precedents: lessons directory empty; 1 published Decisions page parsed (4 eligible decisions, 1 ineligible project-scoped), 1 draft page skipped.
* Read-only distinct-value queries on coded columns for `## Values from EDA` (ClassOfBusiness, ClaimType, ClaimStatus, ParticipationType, risk_covered, rate_type, currency_code).

## Checks
| check | result | detail |
|---|---|---|
| branch | pass | Git folder on genie-build-development-v4 |
| parse_glossary | pass | 32 of 32 files parse; domain, subdomain, https source, Definition, Business context, Data usage starting `Source tables:` on every term |
| owner_definitions_verbatim | pass | 6 overlays equal the owner Definition text exactly |
| research_urls | pass | 01: 19, 02: 14, 03: 8, 04: 7, 05: 4 distinct URLs |
| no_workspace_identifiers | pass | no catalog, user, warehouse, domain or page ids in docs/research or docs/semantics |
| subdomain_assignment | pass | all 15 source tables assigned to exactly one subdomain in 05 |
| proxies_flagged | pass | 02 `proxy` column; `Proxy:` lines on 5 terms |
| values_from_eda | pass | 4 terms carry `## Values from EDA` with `values_from_eda: true` |
| precedents | pass | 06 lists every eligible precedent and states no lessons were found |

## Key findings for later sessions
* The source data holds only cargo: ClassOfBusiness = `Marine Cargo`, ClaimType = `Cargo`, risk_covered = `CARGO INTERNATIONAL`. Hull and marine liability rows would be empty.
* No earned premium, voyage date, declaration, deposit premium or IBNR columns exist; earned premium is a pro rata proxy over the policy period.
* All pas_policy rows are USD; fx_rates has 4 rate types (ECLIPSE, CLOSE, CRRNT, AVG); which one is the "fixed rate" is an owner question.
* Proposed subdomains: `underwriting`, `claims`, `data_quality_controls`.

## Assumptions
* Research file names follow plan 02 (01_terminology ... 05_domain_subdomain_proposal), not the skill's alternative names.
* Tables written as schema.table without the catalog name.
* Loss ratio KPIs are proxies (pro rata earned premium; fee columns as ALAE).
* Precedent net_of_reinsurance conflicts with the gross request and is not carried over; currency_conversion (month-end) is overridden by the fixed-rate rule.
* No line_of_business or shared domain configured; LOB-scoped precedents marked owner check.
* NAIC Ocean Marine line number not extracted; hull benchmark values read from a chart.

## Requests
None.
