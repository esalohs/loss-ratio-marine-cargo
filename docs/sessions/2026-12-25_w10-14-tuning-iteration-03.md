# Session 14 (wave 10): Tuning Iteration 3 (MV-First)

Run 704719560704888, job 748118729338354, task w10_session, mode edit (allow_execute, allow_deploy), continuation 0, 2026-12-25. Status: pass.

The UC skill `genie_build_session_runner` could not be loaded, so the bundle fallback SKILL.md was followed. Skill `ontology-tuning` loaded. Branch genie-build-development-v4, clean (read-only status). SDK `genie_ontology_modeled_knowledge_sdk` 0.1.16 from the released wheel; protocol constants match the skill.

## Work done

1. **Applied tuning_plan_03.md (8 actions, all MV layer or glossary).**
   * claim_financials: top-N comment revised (Claim ID grouping); new measure `Average Severity Per Claim`; cross-view comment extended (return only requested columns).
   * excluded_records: new measure `Has Exceptions`; cross-view comment extended.
   * policy: `Claim Count` comment softened; `Is Immature` comment extended; new measure `Claim Frequency`; cross-view comment extended.
   * Glossary: new `docs/semantics/data_quality_exceptions.md`; dry run (1 create, no collision) then live upsert as DRAFT Page f6e4899f-f511-4d1f-95ce-24c5b2e893fb in domain `domains/2f580409-90c9-411e-a608-cec1651846a2` (approved `workspace.write`); recorded in `docs/resources/created.json`; read back DRAFT, project domain, writer stamp present. `docs/pages/pages_results.md` updated.
2. **Validate and register.** `mv_yaml validate` exit 0 (3 files, 0 errors). Manifest unchanged (rebuilt equals file). `bundle validate --strict` and `bundle deploy --target dev` on ontology-metric-views (0 changed resources; source-linked). `bundle run register_metric_views` run 492971137486068: SUCCESS (all 5 tasks). Spot check on the registered views: Has Exceptions = 'No', Average Severity Per Claim equals Incurred / Claim Count (113,156.82), Claim Frequency 1.067 (223 / 209).
3. **Evaluate.** No agent change, so ontology-genie-agents was not redeployed (`bundle validate --strict` dev passed). `benchmark.run_eval` on space 01f20090667317c8ba2ac16cadf5937e: eval run 01f200a7b0c3147499b1d9c327e3ea98, started 2026-12-25T21:11:02Z, DONE, 147 questions, 0 errors, 13 needs_review.
   * Tuning: 65/112 = 58.0% (-7.1pp vs iteration 2)
   * Holdout: 23/35 = 65.7%
   * `benchmark.asymptote`: reached = false (holdout 5.7pp below its best; tolerance 2.86pp; noise 4.66pp; 3 fix iterations).
   Appended the iteration 3 entry to `docs/tuning/accuracy_history.json` (4 entries) and wrote `docs/tuning/iterations/03.md` (no holdout ids listed).
4. **Outcomes.** Plan 03 actions marked applied with outcomes: b-033, x-003, x-018 fixed; `Has Exceptions` harmful (b-111, b-114 regressed); a-035, x-015, x-016, b-012, b-027 still failing.
5. **Next plan.** Wrote `docs/tuning/tuning_plan_04.md`: 2 reverts (Has Exceptions, Is Immature grouping wording), 9 MV-layer actions (Rule codes and synonyms, always return a count measure, Excluded Share measure, Maturity Status routing, Claim Frequency redefined per policy written, case reserves routing, COALESCE for nil incurred, severity with claim count), 1 step-9 agent instruction for a-035 with an exhaustion record. No holdout id cited. Benchmark note for the owner: 8 excluded-records questions are needs_review only because the table is empty.

## Checks

| Check | Result |
| --- | --- |
| mv_yaml validate ontology-metric-views/metric_views | pass (exit 0) |
| bundle validate --strict (ontology-metric-views, dev) | pass |
| register_metric_views run after the YAML change | pass (492971137486068 SUCCESS) |
| bundle validate --strict (ontology-genie-agents, dev) | pass |
| iteration_03 (new history entry from eval started after build start, plan 03 outcomes, iterations/03.md) | pass |
| next_plan (tuning_plan_04.md, asymptote not reached) | pass |
| mv_first (plan 03 all MV/glossary; plan 04 step 9 only with exhaustion record) | pass |
| UC Page read-back | pass |

## Files

* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claim_financials.yml (updated)
* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_excluded_records.yml (updated)
* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy.yml (updated)
* docs/semantics/data_quality_exceptions.md (new)
* docs/pages/pages_results.md (updated)
* docs/resources/created.json (updated: 1 page)
* docs/tuning/accuracy_history.json (updated)
* docs/tuning/iterations/03.md (new)
* docs/tuning/tuning_plan_03.md (updated: statuses and outcomes)
* docs/tuning/tuning_plan_04.md (new)

Assets: metric views re-registered in crb_we_marine_uat.dev_ethan_lee_marine_cargo_published; UC Page f6e4899f-f511-4d1f-95ce-24c5b2e893fb (DRAFT). No Git command beyond read-only status, no memory write.

## Assumptions

* The approved `workspace.write` on UC Pages for this project's glossary terms covers creating the new DRAFT Page named in plan 03 action 8 (same domain, same writer, recorded in created.json).
* Plan 03 action 3 conflicts with the excluded_records view comment "Never wrap in CASE WHEN"; applied as written, and plan 04 reverts it.

## For later sessions

* Iteration 4 applies tuning_plan_04.md: revert first, then MV actions, then the a-035 agent instruction (redeploy ontology-genie-agents only for that action).
* Accuracy so far (tuning / holdout): baseline 62.5 / 65.7, it1 66.1 / 60.0, it2 65.2 / 71.4, it3 58.0 / 65.7. Run-to-run noise is about 4.7pp.
