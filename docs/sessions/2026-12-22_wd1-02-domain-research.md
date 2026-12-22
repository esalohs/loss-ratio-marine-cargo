# Session 02 — Domain research (wave d1)

* Status: pass
* SDK: 0.1.14
* Date: 2026-12-22
* Run: wave d1, session 02, continuation 0

## What was done
* Researched marine cargo terminology, loss ratio KPIs, regulatory context and benchmarks on the web (7 of 10 searches).
* Wrote research docs 01-06 in `docs/research/` and 31 glossary term files in `docs/semantics/` with `pages.write_terms`; `pages.parse_glossary` parses all 31 (0 rejects).
* 8 terms overlay owner terms (Claim, Loss, Reserve, Movement, Settlement, Policy, Participation, Client); their Definition is copied verbatim from `docs/glossary/shared/` (checked programmatically).
* 6 terms with coded columns carry `## Values from EDA` (`values_from_eda: true`); code meanings are not guessed.
* Precedents: 5 eligible decisions from 2 published `Decisions:` Pages and 2 applicable lessons, with each depends_on condition marked against metadata evidence (`06_precedents.md`).
* Proposed domain `marine_cargo_loss_ratio` with subdomains claims, premium, loss_ratio, data_quality; all 15 source tables assigned (2 shared dimensions with a home subdomain).

## Problems
* No earned or final adjusted premium column exists in the source metadata, so all loss ratio KPIs are marked as proxies on booked gross premium at carrier share.
* No conveyance (vessel or voyage) column and no explicit general average flag were found in metadata; location fields and claim type codes are the nearest candidates, to be checked in EDA.
* No reinsurance columns exist; the precedent `net_of_reinsurance` condition does not hold on metadata. The request's gross vs net axis is about recoveries, not reinsurance.
* Benchmarks: insurer-level peer ranges, GA share and net-of-recoveries cargo ratios are `not found`. Some search answers were truncated; only values seen in sources are used.
* The gross vs net of recoveries convention differs between sources (Lloyd's gross is after salvage); recorded as an open question.

## Decisions
* File name `01_terminology.md` and `04_benchmarks.md` follow plan 02's text; the domain research skill names them `01_domain_overview.md` and `04_industry_benchmarks.md`. Content follows the skill template.
* `shared_domain_id` and `precedents.page_domains` are not configured, so the parent domain of the Pages domain was listed as the extra precedents discovery domain (assumption).
* Source tables are written as `<schema>.<table>` without the catalog to keep the docs free of internal catalog names.
* Not every owner term was overlaid (Claim Section, Claimant, Coverage, Damage, Incident, Insurer, Layer, Placement remain owner-only); they need no cargo-specific addition at this stage.

## Files modified
* docs/research/01_terminology.md
* docs/research/02_kpi_definitions.md
* docs/research/03_regulatory_context.md
* docs/research/04_benchmarks.md
* docs/research/05_domain_subdomain_proposal.md
* docs/research/06_precedents.md
* docs/semantics/*.md (31 files)
* docs/sessions/2026-12-22_wd1-02-domain-research.md

## Checks
* parse_glossary on docs/semantics: 31 parsed, 0 rejects — pass
* Owner Definitions unchanged in 8 overlays — pass
* Every term: domain set, at least one https source, data_usage starts with `Source tables:` — pass
* Research docs 01-05 each have `## Sources` with https links (at least 3 for 01-04) — pass
* No workspace identifiers (catalog names, user names, domain ids) in docs/research or docs/semantics — pass
* Every source table assigned to one subdomain or shared with a home — pass (15 of 15)
* Web searches within budget — pass (7 of 10)

## Requests
* None.
