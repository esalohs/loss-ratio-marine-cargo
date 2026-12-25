# Session 12 (wave 8): Tuning Iteration 1 (MV-First)

Run 704719560704888, job 748118729338354, task w8_session, mode edit (allow_execute, allow_deploy), continuation 0, 2026-12-25. Status: pass.

The UC skill `genie_build_session_runner` could not be loaded, so the bundle fallback SKILL.md was followed. Skill `ontology-tuning` loaded by name (Genie Code user skill). Branch checked read-only via the Repos API: genie-build-development-v4 at 075d76d430. SDK `genie_ontology_modeled_knowledge_sdk` `__version__` 0.1.16, installed from the released wheel. Protocol constants in the module match the skill table.

## Work done

1. **Applied tuning_plan_01.md (13 actions, all MV-layer steps 1-2).** All actions applied to the three metric view YAML files:
   - `mv_marine_cargo_loss_ratio_claim_financials`: cross-view CTE comment, top-N ORDER BY comment, Outstanding Reserves routing comment.
   - `mv_marine_cargo_loss_ratio_excluded_records`: empty-table handling comment, Action filter comment, Policy ID per-policy comment, Rule synonyms (check, data quality check, validation rule), Rule per-rule-filter comment, Excluded Record Count synonym (removed records).
   - `mv_marine_cargo_loss_ratio_policy`: Claim Count routing comment, Is Immature aggregate comment, Valuation Date show-it comment, Gross Incurred Loss Ratio edge-case comment, cross-view CTE comment.
   - `mv_yaml validate` passed: 3 files, 0 errors, 0 warnings. Manifest unchanged (no new views).

2. **Deployed and registered.** `bundle validate --strict` passed (ontology-metric-views, dev). `bundle deploy --target dev`: 0 changed resources. `bundle run register_metric_views --target dev`: run 790872993053995, SUCCESS at 19:42Z. All 3 metric views registered with updated comments and synonyms verified in Unity Catalog.

3. **Evaluation (iteration 1).** Eval run `01f2009b660b16a9b60d4f10a6408194`, started 2026-12-25T19:43:03Z (after build run start). 147 questions, 95 matches_expected, 17 needs_review, 0 unit_mismatch, 0 errors.
   - Tuning: 74/112 = 66.1% (+3.6pp from baseline 62.5%)
   - Holdout: 21/35 = 60.0% (-5.7pp from baseline 65.7%)
   - `passes_gate`: False
   - `accuracy_history.json` appended (iteration 1 entry).
   - `iterations/01.md` written via `benchmark.write_iteration_md`.

4. **Triage.** 38 tuning-split failures (was 42). 8 fixed (a-025, a-035, b-010, b-012, b-033, x-009, x-022, x-043). 4 regressions (a-023: policy Claim Count comment routed per-claim averages to wrong view; b-032: share multiplied by 100; x-010: merged excluded/flagged counts; x-011: ILIKE instead of exact match).
   - Join issue (cross-view): 22 failures (was 23, net -1). The agent now uses CTEs but adds spurious IS NOT NULL filters and wrong aliases.
   - Excluded-records empty-table: 12 failures (was 11 counting differently, net roughly flat). The agent still improvises on the 0-row table.
   - Single-view filter/edge: 4 failures.

5. **Tuning plan 02.** 10 actions, all MV-layer (steps 1-2). Key changes: revise Claim Count comments to fix a-023 regression, strengthen cross-view comments re IS NOT NULL and CROSS JOIN, strengthen empty-table comment, add fraction-not-percentage comment for Policies With Claims.

6. **Asymptote.** Not reached: 1 plan applied, need at least 3. Holdout dropped 5.7pp (above tolerance 2.86pp), which is concerning — the cross-view comment may have caused noise. Plan 02 reverts the problematic Claim Count comment.

## Checks

| Check | Result |
|---|---|
| mv_yaml validate (3 files) | pass (0 errors) |
| bundle validate --strict (ontology-metric-views, dev) | pass |
| bundle deploy + register_metric_views (run 790872993053995) | pass (SUCCESS) |
| bundle validate --strict (ontology-genie-agents, dev) | pass |
| iteration_01 (eval run after build start, accuracy_history.json entry) | pass (eval 01f2009b660b16a9b60d4f10a6408194, started 19:43Z > build start) |
| next_plan (tuning_plan_02.md exists) | pass |
| mv_first (all 13 actions at MV layer, 0 agent-layer changes, no exhaustion record needed) | pass |

## Files

* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claim_financials.yml (updated: comments)
* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_excluded_records.yml (updated: comments, synonyms)
* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy.yml (updated: comments)
* docs/tuning/tuning_plan_01.md (updated: outcomes marked applied)
* docs/tuning/accuracy_history.json (updated: iteration 1 entry appended)
* docs/tuning/iterations/01.md (new)
* docs/tuning/tuning_plan_02.md (new)

Assets: Metric views crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.mv_marine_cargo_loss_ratio_{claim_financials, excluded_records, policy} re-registered. No Git command, no memory write.

## For later sessions

* Tuning plan 02 has 10 MV-layer actions. Session 13 (iteration 2) applies them: revise Claim Count comments, strengthen cross-view and empty-table comments, add fraction comment.
* Holdout dropped 5.7pp from baseline. Watch for overfitting on the cross-view pattern. If holdout continues dropping in iteration 2, revert the latest agent-layer changes (none yet) or the most aggressive MV comments.
* The excluded_records 0-row handling is the most stubborn pattern. If plan 02's strengthened comment still fails, escalate to a new measure (step 6) or agent instruction (step 9 with exhaustion record).
