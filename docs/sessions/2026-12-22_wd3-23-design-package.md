# Session 23 (wave d3): Gate 1 design package

Run 38903460339659, 2026-12-22. Mode: edit. SDK `genie_ontology_modeled_knowledge_sdk` 0.1.14, installed from the 0.1.14 release wheel.

## Problems
* The amounts on the movement-level staging do not reproduce the curated claim totals: plain sum 185,420 incurred, active rows 70,010, latest movement -4,692,994.8, against 24,668,994.
* No source column records conveyance. Only written premium exists (no earned premium). Premium is USD only, while claims are USD, GBP and EUR.
* `docs/joins/joins.json` has 0 joins, so the `cross_system_joins` confirm list (which needs at least 1 item) cannot be written.
* Run as a subprocess, `wtw-agentic-de shared-glossary` failed on notebook auth (exit 2).

## Root causes
* The staging movements include reversals. The rebuilt claim x interest table applies the netting rules, and it ties to the curated detail.
* The CLI auth failure came from the subprocess, which has no notebook context. The same command run in-process (`cli.main`) succeeded.

## Changes
* docs/design/pipeline_design.md: covers the transform tables t_claim, t_claim_financials, t_claim_interest, t_policy, t_fx_rate and t_client, each with expectations and a `_quarantine` table. It also covers the published tables claim_loss, policy_loss_ratio, claim_loss_by_client_year_currency, dim_client and dim_policy, plus the control reconciliation.
* reviews/gate1-design/round-1: README.md (anchored sections, plus joins and ERD, data quality budget, precedents and glossary), questions.yaml (21 questions), erd.html and erd.md (from `erd.write`), and shared_terms.md and .json (glossary dry run).

## Decisions
* Round 1 (no reviews/ folder or decisions.yaml existed); decisions.yaml not written (round 2+ only).
* Claim amounts from published.loss_claims_financial_detail; GA split from transform.int__eclipse_claims_rebuilt; staging movements not used for amounts (no tested rule reproduces).
* Underwriting year = policy inception year; client = local party_id; premium = written gross_premium USD; USD via ECLIPSE as-of valuation 2026-12-20.
* cross_system_joins question omitted because there are zero cross-system joins.
* Files in reviews/gate1-design/round-1 written via Workspace API upload / SDK writers from validated in-memory content.

## Files
* docs/design/pipeline_design.md
* reviews/gate1-design/round-1/README.md
* reviews/gate1-design/round-1/questions.yaml
* reviews/gate1-design/round-1/erd.html
* reviews/gate1-design/round-1/erd.md
* reviews/gate1-design/round-1/shared_terms.md
* reviews/gate1-design/round-1/shared_terms.json

## Checks
* control_client_incurred_claims_reproduced: pass (220/220 keys within tolerance; 0 only-control, 0 only-source; totals 24,668,994 / 24,598,994 / 70,000 equal)
* expectation_test_queries: pass (all warn/drop expectations fail 0 rows today)
* ga_split_ties_to_financials: pass (claims_rebuilt paid and summed outstanding match financial detail on 224/224 claim-currency pairs)
* erd_write: pass (erd.write wrote erd.html, erd.md (8 tables, 15 joins); round 1 so no decisions/root)
* shared_glossary_dry_run: pass (in-process cli rc 0: would create 16, differs 0, errors 0 (subprocess run failed on notebook auth, exit 2, then run in-process))
* precedents_pick_gate1: pass (2 individual (adapt), carry_over 1, not_applicable 2, owner_check 0)
* questions_schema_valid: pass (0 jsonschema errors against review_questions.schema.json (SDK 0.1.14), 21 questions, re-read from workspace)
* evidence_anchors_exist: pass (every evidence anchor resolves to a README heading)
* answers_and_sign_off_null: pass (all answers, item answers and sign_off fields null; created quoted string)
* cross_system_joins_confirm_list: skipped (docs/joins/joins.json has 0 joins; confirm_list needs >=1 item, SDK erd.apply_reviews supports Gate 1 without it; noted in README #joins)
* glossary_questions: skipped (0 differs rows, 0 project overrides, no docs/context/glossary_conflicts.md)
* design_requests_resolved: skipped (round 1; check applies to round 2+)

## Questions written (questions.yaml)
* source_table_scope (confirm_list)
* claim_amount_source (choice)
* general_average_split (choice)
* underwriting_year_definition (choice)
* client_grain (choice)
* precedent_seed_cargo_demo_earned_premium_denominator (choice)
* premium_client_attribution (choice)
* precedent_seed_cargo_demo_currency_conversion (choice)
* fx_rate_type (choice)
* fx_rate_date (choice)
* original_currency_loss_ratio (choice)
* net_of_recoveries (choice)
* staging_claim_filter (choice)
* conveyance_source (data_gap)
* earned_premium_source (data_gap)
* control_client_incurred_claims (finding)
* join_failed_loss_claims_to_client_party_global (finding)
* join_failed_stg_to_client_party_global (finding)
* join_failed_stg_to_client_party (finding)
* precedents_carry_over (confirm_list)
* precedents_not_applicable (confirm_list)

## Requests
* None.
