# Session 13 (wave 9): Tuning Iteration 2 (MV-First)

Run 704719560704888, job 748118729338354, task w9_session, mode edit (allow_execute, allow_deploy), continuation 0, 2026-12-25. Status: pass.

The UC skill `genie_build_session_runner` could not be loaded, so the bundle fallback SKILL.md was followed. Skill `ontology-tuning` loaded by name (Genie Code user skill). Branch checked read-only via the Repos API: genie-build-development-v4 at 39238c150f0a. SDK `genie_ontology_modeled_knowledge_sdk` `__version__` 0.1.16, installed from the released wheel. Protocol constants in the module match the skill table.

## Work done

1. **Applied tuning_plan_02.md (10 actions, all MV-layer steps 1-2).** All actions applied to the three metric view YAML files:
   - `mv_marine_cargo_loss_ratio_claim_financials`: revised Claim Count comment (per-claim average routing), strengthened cross-view comment (IS NOT NULL, aliases, CROSS JOIN, exact match).
   - `mv_marine_cargo_loss_ratio_excluded_records`: revised empty-table comment (never CASE WHEN/HAVING, empty=correct), added Rule synonym "check name", added Excluded Record Count GROUP BY comment, strengthened cross-view comment (CROSS JOIN, exact match).
   - `mv_marine_cargo_loss_ratio_policy`: revised Claim Count comment (SUM, claim_financials routing), added Policies With Claims fraction comment, revised Gross Incurred Loss Ratio edge-case comment (HAVING EP<=0, immature), strengthened cross-view comment (IS NOT NULL, aliases, CROSS JOIN, exact match).
   - `mv_yaml validate` passed: 3 files, 0 errors, 0 warnings. Manifest unchanged (no new views).

2. **Deployed and registered.** `bundle validate --strict` passed (ontology-metric-views, dev). `bundle deploy --target dev`: 0 changed resources. `bundle run register_metric_views --target dev`: run 256700832510779, SUCCESS at 20:26Z. All 3 metric views re-registered; comments verified in Unity Catalog.

3. **Evaluation (iteration 2).** Eval run `01f200a184e2156387b43a7bac06b5ae`, started 2026-12-25T20:26:51Z (after build run start). 147 questions, 98 matches_expected, 19 needs_review, 0 unit_mismatch, 0 errors.
   - Tuning: 73/112 = 65.2% (-0.9pp from iteration 1 66.1%; +2.7pp from baseline 62.5%)
   - Holdout: 25/35 = 71.4% (+11.4pp from iteration 1 60.0%; +5.7pp from baseline 65.7%)
   - `passes_gate`: False
   - `accuracy_history.json` appended (iteration 2 entry).
   - `iterations/02.md` written via `benchmark.write_iteration_md`.

4. **Triage.** 39 tuning-split failures (was 38). 8 fixed (a-023, b-032, b-034, x-010, x-011, x-012, x-025, x-035). 9 regressions (a-035, a-050, b-012, b-027, b-033, x-009, x-013, x-022, x-043).
   - Iteration 1’s 4 regressions all fixed: a-023 (Claim Count routing fixed), b-032 (fraction not percentage), x-010 (CROSS JOIN for keyless), x-011 (exact match).
   - 6 of 9 regressions are questions that iteration 1 had fixed: a-035 (top-N), b-012 (developing years), b-033 (claims per YoA), x-009, x-022, x-043. The revised policy Claim Count comment likely over-steered routing.
   - Excluded-records empty-table: 14 failures (up from 12; a-050 regressed). Still the most stubborn pattern.
   - Cross-view: ~20 failures, still the largest category.

5. **Tuning plan 03.** 8 actions, MV-layer (steps 1, 5, 6, 8). Key changes: soften policy Claim Count routing comment, add Average Severity Per Claim measure to claim_financials, add Has Exceptions measure to excluded_records, add Claim Frequency measure to policy, add glossary term for data quality exceptions, refine cross-view comment (no extra columns), fix Is Immature comment for b-012/b-027. Exhaustion records prepared for excluded-records failures in case plan 04 needs step 9.

6. **Asymptote.** Not reached: 2 plans applied, need at least 3. Holdout gap = 0.0pp (within tolerance 2.86pp — recovered from iteration 1’s dip).

## Checks

| Check | Result |
|---|---|
| mv_yaml validate (3 files) | pass (0 errors) |
| bundle validate --strict (ontology-metric-views, dev) | pass |
| bundle deploy + register_metric_views (run 256700832510779) | pass (SUCCESS 20:26Z) |
| bundle validate --strict (ontology-genie-agents, dev) | pass |
| iteration_02 (eval run after build start, accuracy_history.json entry) | pass (eval 01f200a184e2156387b43a7bac06b5ae, started 20:26:51Z > build start) |
| next_plan (tuning_plan_03.md exists) | pass |
| mv_first (all 10 actions at MV layer, 0 agent-layer changes, no exhaustion record needed) | pass |

## Files

* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claim_financials.yml (updated: comments)
* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_excluded_records.yml (updated: comments, synonyms)
* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy.yml (updated: comments)
* docs/tuning/tuning_plan_02.md (updated: outcomes marked applied)
* docs/tuning/accuracy_history.json (updated: iteration 2 entry appended)
* docs/tuning/iterations/02.md (new)
* docs/tuning/tuning_plan_03.md (new)

Assets: Metric views crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.mv_marine_cargo_loss_ratio_{claim_financials, excluded_records, policy} re-registered. No Git command, no memory write.

## For later sessions

* Tuning plan 03 has 8 MV-layer actions including 2 new measures, 1 glossary term and comment refinements. Session 14 (iteration 3) applies them.
* Holdout recovered to 71.4% (best so far), but tuning dipped 0.9pp. The net is roughly flat on tuning (+2.7pp from baseline), positive on holdout (+5.7pp from baseline). The plan 02 Claim Count comment was too directive; plan 03 softens it.
* The excluded-records empty-table pattern is the most stubborn (14 failures, two plan iterations of comments). Plan 03 adds a Has Exceptions measure and a glossary term. If those fail, plan 04 should escalate to an agent instruction (step 9) with exhaustion records.
* 6 questions that iteration 1 fixed regressed in iteration 2. Plan 03 addresses the regressions (soften Claim Count, fix Is Immature comment, add top-N detail to claim_financials). Watch for further seesaw.
