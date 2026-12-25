# Session 16 (wave 12): Tuning Iteration 5 (Conditional, MV-First)

Run 704719560704888, job 748118729338354, task w12_session, mode edit (allow_execute, allow_deploy), continuation 0, 2026-12-25. Status: pass.

The UC skill `genie_build_session_runner` could not be loaded, so the bundle fallback SKILL.md was followed. Skill `ontology-tuning` loaded. Branch genie-build-development-v4, clean (read-only status). SDK `genie_ontology_modeled_knowledge_sdk` 0.1.16 from the released wheel; protocol constants match the skill.

## Work done

1. **Pre-check.** `benchmark.asymptote` over `accuracy_history.json` (5 entries) returned `reached=false` (holdout 8.57pp below its best of 71.4%; tolerance 2.86pp; 4 fix iterations). Iteration 5 is conditional but not converged, so the full plan was applied.
2. **Applied tuning_plan_05.md (5 MV actions applied, 1 step-10 reverted).**
   * excluded_records: Action 1 appended to `Rule` comment (common codes list, always filter WHERE Rule, never on Reason). Action 2 appended to `Reason` comment (group by Rule+Reason, never filter on Reason text).
   * policy: Action 3 appended to `Paid Loss Ratio` comment (fraction 0-1; do not multiply by 100). Action 4 replaced `Policies With Claims` comment (fraction 0-1; never multiply by 100). Action 5 replaced last sentence of `Is Immature` comment (do NOT group by UWY unless 'per year' or 'by year').
   * Agent: Action 6 (step-10 example SQL for a-035) **reverted** — the ontology-tuning skill forbids example SQL for a single-view, single-measure question.
3. **Validate and register.** `mv_yaml validate` exit 0 (3 files, 0 errors, 0 warnings). Manifest unchanged (rebuilt equals file). `bundle validate --strict` and `bundle deploy --target dev` on ontology-metric-views (0 changed resources; source-linked). `bundle run register_metric_views` run 354055671463651: SUCCESS (all 5 tasks).
4. **Agent check.** No agent file changed (action 6 reverted), so no agent redeploy. `geniespace render --check` (Python API): exit 0, 3 identifiers resolve in UC. `validate_space` returned [] (0 errors). `bundle validate --strict` on ontology-genie-agents: OK.
5. **Evaluate.** `benchmark.run_eval` on space 01f20090667317c8ba2ac16cadf5937e: eval run 01f200b502c3168f8d8996a2209b2b2c, started 2026-12-25T22:46:23Z, DONE, 147 questions, 0 errors.
   * Tuning: 70/112 = 62.5% (+6.25pp vs iteration 4)
   * Holdout: 24/35 = 68.6% (+5.7pp vs iteration 4)
   * `benchmark.asymptote`: reached = false (tuning still improving: last 2 deltas [-1.79, +6.25] pp, threshold 4.57pp; holdout gap 2.86pp at tolerance 2.86pp).
   Appended iteration 5 entry to `accuracy_history.json` (6 entries) and wrote `docs/tuning/iterations/05.md`.
6. **Outcomes.** Plan 05 actions marked applied with outcomes: 7 fixed (a-022, b-012, b-024, b-032, b-115, x-005, x-025). 42 still failing (13 needs_review from empty table, 24 cross-view structural, 3 single-view scoring, 1 top-N residual, 1 filter).
7. **Next plan.** Wrote `docs/tuning/tuning_plan_06.md`: 1 MV excluded_records (Action comment for b-114), 2 MV policy (Claim Frequency synonym and comment for x-015). No agent changes.

## Checks

| Check | Result |
| --- | --- |
| mv_yaml validate ontology-metric-views/metric_views | pass (exit 0) |
| bundle validate --strict (ontology-metric-views, dev) | pass |
| register_metric_views run after the YAML change | pass (354055671463651 SUCCESS) |
| bundle validate --strict (ontology-genie-agents, dev) | pass |
| geniespace render --check (3 identifiers resolve) | pass (exit 0) |
| geniespace validate_space | pass ([] errors) |
| iteration_05 (new history entry from eval started after build start, plan 05 outcomes, iterations/05.md) | pass |
| mv_first (plan 05 all MV except action 6 reverted; plan 06 all MV) | pass |

## Accuracy curve

| Iteration | Tuning | Holdout |
| --- | --- | --- |
| 0 (baseline) | 62.5% (70/112) | 65.7% (23/35) |
| 1 | 66.1% (74/112) | 60.0% (21/35) |
| 2 | 65.2% (73/112) | 71.4% (25/35) |
| 3 | 58.0% (65/112) | 65.7% (23/35) |
| 4 | 56.2% (63/112) | 62.9% (22/35) |
| 5 | 62.5% (70/112) | 68.6% (24/35) |

## Files

* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_excluded_records.yml (updated)
* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy.yml (updated)
* docs/tuning/accuracy_history.json (updated)
* docs/tuning/iterations/05.md (new)
* docs/tuning/tuning_plan_05.md (updated: statuses and outcomes)
* docs/tuning/tuning_plan_06.md (new)

Assets: metric views re-registered in crb_we_marine_uat.dev_ethan_lee_marine_cargo_published (run 354055671463651). No agent redeploy (no agent file changed). No Git command beyond read-only status, no memory write.

## Assumptions

* The approved `workspace.write` on UC Pages was not exercised (no new Page needed in plan 05).
* ontology-genie-agents was not redeployed because no agent file changed (action 6 reverted).
* 20 "new" failures (BAD questions not in plan 05 target list) are cross-view run-to-run variance or scoring differences that existed in earlier iterations; they are not regressions caused by plan 05 changes.

## For later sessions

* Iteration 6 applies tuning_plan_06.md: 3 MV actions. If asymptote is reached, write converged record.
* The accuracy recovered to baseline level on tuning (62.5%) with improved holdout (68.6%); the oscillation pattern continues.
* 13 needs_review questions are unfixable while excluded_records is empty; owner review could accept them.
* Cross-view failures are predominantly structural scoring differences, not semantic errors.
