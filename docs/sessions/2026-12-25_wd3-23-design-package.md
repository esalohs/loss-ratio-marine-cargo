# Session 23 (wave d3): Design and Gate 1 review package

Run 909590391155733, job 748118729338354, branch genie-build-development-v4 (head edcdbcbda758f281e1fc0f024b9a2154e3bf8ae8), 2026-12-25. SDK `genie_ontology_modeled_knowledge_sdk` 0.1.16 on serverless. Status: pass.

## Outputs
* `docs/design/pipeline_design.md`: 4 transform tables (`t_fx_rate`, `t_policy`, `t_claim`, `t_claim_financial`) with expectations, quarantine tables and rows failing today; 4 published tables (`policy_loss_ratio`, `loss_ratio_by_year_class`, `claim_financials`, `excluded_records`); control rule and result; expected results by underwriting year.
* `reviews/gate1-design/round-1/erd.html`, `erd.md`: written by `erd.write(["docs/data_profiles/joins.json","docs/joins/joins.json"], ...)` (6 tables, 6 joins; no decisions ledger yet).
* `reviews/gate1-design/round-1/README.md`: sections for every question plus `joins`, `data-quality-budget`, `control-reproduction`, `precedents`, `glossary`, `queries`.
* `reviews/gate1-design/round-1/questions.yaml`: 18 questions (4 confirm lists: source_table_scope, exclusion_rules, precedents_carry_over, precedents_not_applicable; 12 choices incl. 2 precedent choices; 1 data gap; 1 finding).

## Key results (read-only SQL, serverless)
* All 20 expectations fail 0 rows today (failed = 0, dropped = 0).
* Control `client_incurred_claims`: 220/220 keys matched and within tolerance for incurred, paid, outstanding; totals 24,668,994 / 24,598,994 / 70,000 equal; no extra source keys.
* Prototype portfolio (USD, ECLIPSE, earned to 2026-12-25): earned premium 135,983,562, incurred 25,233,970, loss ratio 0.1856; per-year figures equal `claims_stats_policy_summary` for paid, outstanding, incurred, claims and written premium.
* Precedents (pick_gate1): individual `currency_conversion` (adapt), `ibnr_excluded` (owner check); carry over `earned_premium_denominator`; not applicable `net_of_reinsurance`. No lessons.

## Validation
* `cli.schema_errors(sheet, "review_questions")`: [] (no errors).
* `cli.sheet_problems(sheet)`: 20 problems, all "not answered" / "no include/exclude answer" and the 3 sign_off fields, as expected for a blank sheet.
* A copy filled with the recommended answers and a sign-off: 0 schema errors, 0 problems.
* `decisions.findings_without_fix_change(sheet)`: [].
* Every `evidence` anchor exists in README.md (checked against the heading slugs); all ids match `^[a-z][a-z0-9_]*$`.

## Assumptions
* No `cross_system_joins` confirm list: `docs/joins/joins.json` has 0 cross-system joins (one declared source system) and a confirm list needs at least one item. Stated in README `#joins`.
* No glossary questions: 0 project glossary overrides and no `docs/context/glossary_conflicts.md`.
* No join findings: all 6 joins proven with 0 orphans.
* Valuation date default = pipeline run date (domain context "today"); alternative offered.
* `net_of_reinsurance` verdict is not applicable (its condition fails) although its line of business is also unknown.
* Allocated claims expenses are already inside paid and outstanding totals; not added again (question ace_treatment).

## Requests
* None.
