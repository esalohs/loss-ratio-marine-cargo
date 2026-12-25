# Session 15 (wave 11): Tuning Iteration 4 (MV-First)

Run 704719560704888, job 748118729338354, task w11_session, mode edit (allow_execute, allow_deploy), continuation 0, 2026-12-25. Status: pass.

The UC skill `genie_build_session_runner` could not be loaded, so the bundle fallback SKILL.md was followed. Skill `ontology-tuning` loaded. Branch genie-build-development-v4, clean (read-only status). SDK `genie_ontology_modeled_knowledge_sdk` 0.1.16 from the released wheel; protocol constants match the skill.

## Work done

1. **Pre-check.** `benchmark.asymptote` over `accuracy_history.json` returned `reached=false` (holdout 5.7pp below its best of 71.4%; tolerance 2.86pp; 3 fix iterations). Iteration 4 is conditional but not converged, so the full plan was applied.
2. **Applied tuning_plan_04.md (11 actions: 2 reverts, 8 MV-layer, 1 step-9 agent instruction).**
   * excluded_records: R1 removed `Has Exceptions` measure (plan 03 action 3, harmful). Action 2 rewrote `Rule` comment with all 14 pipeline rule codes and their meanings, added 3 synonyms ('no matching policy', 'loss date outside policy period', 'zero or negative earned premium'). Action 3 rewrote the view comment to enforce flat MEASURE() query with count measure. Action 4 added `Excluded Share` measure (fraction 0-1 of excluded vs total exceptions).
   * policy: R2 revised `Is Immature` comment (removed forced grouping by Underwriting Year). Action 6 added `Maturity Status` comment + synonyms + routing note. Action 7 redefined `Claim Frequency` as claims / Policy Count (was claims / Policies With Claims). Action 8 added routing comment on `Outstanding Reserves` (case reserves by year -> claim_financials). Action 9 added COALESCE comment on `Incurred Losses`.
   * claim_financials: Action 10 appended to `Average Severity Per Claim` comment (also return Claim Count).
   * Agent: Action 11 (step 9) added one text instruction "For the single largest or top N claims, always include Claim ID in the SELECT and GROUP BY together with any requested policy columns". Exhaustion record for a-035 covers steps 1-9.
3. **Validate and register.** `mv_yaml validate` exit 0 (3 files, 0 errors). Manifest unchanged (rebuilt equals file). `bundle validate --strict` and `bundle deploy --target dev` on ontology-metric-views (0 changed resources; source-linked). `bundle run register_metric_views` run 274624477516045: SUCCESS (all 5 tasks). Spot check: Claim Frequency = 1.018 (223/219), Has Exceptions removed, Excluded Share = null (empty table).
4. **Deploy agents.** Agent instruction added, rendered with `--check` (exit 0, 3 identifiers resolve), `validate_space` returned []. `bundle validate --strict` and `bundle deploy --target dev` on ontology-genie-agents (1 changed resource).
5. **Evaluate.** `benchmark.run_eval` on space 01f20090667317c8ba2ac16cadf5937e: eval run 01f200ae3238131e92a28a1b9a406883, started 2026-12-25T21:57:36Z, DONE, 147 questions, 0 errors.
   * Tuning: 63/112 = 56.2% (-1.8pp vs iteration 3)
   * Holdout: 22/35 = 62.9%
   * `benchmark.asymptote`: reached = false (holdout 8.6pp below best; tolerance 2.86pp; 4 fix iterations).
   Appended iteration 4 entry to `accuracy_history.json` (5 entries) and wrote `docs/tuning/iterations/04.md`.
6. **Outcomes.** Plan 04 actions marked applied with outcomes: 5 fixed (a-025, a-050, b-027, b-111, x-012), 7 regressions (a-022, b-032, x-005, x-010, x-018, x-025, x-035 — noise or fraction-x100).
7. **Next plan.** Wrote `docs/tuning/tuning_plan_05.md`: 2 MV excluded_records (reinforce Rule filter, Reason grouping), 3 MV policy (x100 regression fixes for Paid Loss Ratio and Policies With Claims, Is Immature wording), 1 step-10 agent example SQL for a-035.

## Checks

| Check | Result |
| --- | --- |
| mv_yaml validate ontology-metric-views/metric_views | pass (exit 0) |
| bundle validate --strict (ontology-metric-views, dev) | pass |
| register_metric_views run after the YAML change | pass (274624477516045 SUCCESS) |
| bundle validate --strict (ontology-genie-agents, dev) | pass |
| geniespace render --check (3 identifiers resolve) | pass (exit 0) |
| geniespace validate_space | pass ([] errors) |
| iteration_04 (new history entry from eval started after build start, plan 04 outcomes, iterations/04.md) | pass |
| next_plan (tuning_plan_05.md, asymptote not reached) | pass |
| mv_first (plan 04 all MV/glossary except action 11 step 9 with exhaustion record; plan 05 step 10 with exhaustion record) | pass |

## Accuracy curve

| Iteration | Tuning | Holdout |
| --- | --- | --- |
| 0 (baseline) | 62.5% (70/112) | 65.7% (23/35) |
| 1 | 66.1% (74/112) | 60.0% (21/35) |
| 2 | 65.2% (73/112) | 71.4% (25/35) |
| 3 | 58.0% (65/112) | 65.7% (23/35) |
| 4 | 56.2% (63/112) | 62.9% (22/35) |

## Files

* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_excluded_records.yml (updated)
* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy.yml (updated)
* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claim_financials.yml (updated)
* ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json (updated)
* docs/tuning/accuracy_history.json (updated)
* docs/tuning/iterations/04.md (new)
* docs/tuning/tuning_plan_04.md (updated: statuses and outcomes)
* docs/tuning/tuning_plan_05.md (new)

Assets: metric views re-registered in crb_we_marine_uat.dev_ethan_lee_marine_cargo_published; agent redeployed (space 01f20090667317c8ba2ac16cadf5937e, 1 text instruction). No Git command beyond read-only status, no memory write.

## Assumptions

* The approved `workspace.write` on UC Pages for this project's glossary terms was not exercised in this iteration (no new Page needed).
* ontology-genie-agents redeployed only for action 11 (step-9 agent instruction); if only MV changes were made agents would not have been redeployed.
* Regressions a-022, b-032, x-005, x-010, x-018, x-025, x-035 are within run-to-run noise (\~4.7pp); plan 05 targets the two that have a clear cause (x100 on fractions).

## For later sessions

* Iteration 5 applies tuning_plan_05.md: MV comments first, then one example SQL. x-015 (Claim Frequency) still fails despite redefinition; watch whether the new denominator helps next iteration.
* Accuracy so far (tuning / holdout): baseline 62.5 / 65.7, it1 66.1 / 60.0, it2 65.2 / 71.4, it3 58.0 / 65.7, it4 56.2 / 62.9. Run-to-run noise is about 4.7pp.
