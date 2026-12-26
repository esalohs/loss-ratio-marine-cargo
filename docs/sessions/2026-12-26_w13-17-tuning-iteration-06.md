# Session 17 (wave 13): Tuning Iteration 6 (Conditional) and Tuning Summary

Run 704719560704888, job 748118729338354, task w13_continue_session, mode edit (allow_execute, allow_deploy), continuation 1, 2026-12-26. Status: blocked (owner decision on the tuning curve).

The UC skill `genie_build_session_runner` could not be loaded, so the bundle fallback SKILL.md was followed. Skill `ontology-tuning` loaded. SDK `genie_ontology_modeled_knowledge_sdk` 0.1.16 installed from the released wheel; constants match the skill (MIN_FIX_ITERATIONS 3, MAX_FIX_ITERATIONS 6, ASYMPTOTE_WINDOW 2).

## Work done

1. **Continuation 0 (earlier run):** branch genie-build-development-v4 checked; `benchmark.asymptote` pre-check reached=false; plan 06 actions 1-3 applied to the metric view YAML; `mv_yaml validate` exit 0, manifest unchanged; ontology-metric-views deployed (dev) and `register_metric_views` run 189853533413430 SUCCESS.
2. **Agent check:** no agent file changed in plan 06 (agent file last changed in iteration 4), so no agents redeploy. `bundle validate --strict --target dev` OK on ontology-genie-agents and ontology-metric-views.
3. **Evaluate:** `benchmark.run_eval` on space 01f20090667317c8ba2ac16cadf5937e: eval run 01f200c33b0917699227d2c46be7b904, started 2026-12-26T00:28:10Z, DONE, 147 results, 0 errors. Called without `questions=`, so results were remapped to question ids afterwards (benchmark_id, then question text; 147/147 mapped) before `benchmark.score`.
   * Tuning 65/112 = 58.0% (-4.46 pp); holdout 23/35 = 65.7% (-2.86 pp); overall 59.9%.
   * `benchmark.asymptote`: reached=false, **exhausted=true** (6 plans applied; last deltas [6.25, -4.46] pp vs threshold 4.66; holdout gap 5.71 pp vs tolerance 2.86).
4. Appended iteration 6 to `accuracy_history.json` (7 entries), wrote `iterations/06.md` (plus outcome section), marked plan 06 actions applied with outcomes. No tuning_plan_07.md (MAX_FIX_ITERATIONS).
5. Wrote `docs/tuning/tuning_summary.md`: curve, changes by ladder step, 47 remaining tuning failures with category and steps tried, 1 agent instruction / 0 example SQL.

## Checks

| Check | Result |
|---|---|
| iteration_06 (plan 06 applied, new history entry from eval started 2026-12-26T00:28:10Z, after build start; iterations/06.md) | pass |
| asymptote | fail: reached=false, exhausted=true; docs/tuning/owner_acceptance.md does not exist |
| tuning_summary | pass |
| mv_first (plan 06 all MV; only agent change since baseline is the plan 04 step-9 instruction, with exhaustion record) | pass |
| bundle validate --strict (ontology-metric-views, dev) | pass |
| bundle validate --strict (ontology-genie-agents, dev) | pass |
| register_metric_views after YAML change | pass (189853533413430, continuation 0) |

## Files

* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_excluded_records.yml (continuation 0)
* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy.yml (continuation 0)
* docs/tuning/tuning_plan_06.md, docs/tuning/accuracy_history.json, docs/tuning/iterations/06.md (new), docs/tuning/tuning_summary.md (new)

Assets: metric views re-registered (continuation 0). UC Pages not touched. No Git command beyond read-only status, no memory write.

## For the owner

* Tuning is exhausted without reaching the asymptote. Accept the curve with `wtw-agentic-de accept-tuning --reason "..."` (writes docs/tuning/owner_acceptance.md) or append iterations; the wave 13 `asymptote` check fails until then.
* 13 questions depend on the empty `excluded_records` source; about 30 failures are scorer SQL-shape differences (see tuning_summary.md).
