# Session 17 (wave 13): Tuning iteration 6 (conditional) & Tuning Summary

Build run 805753520535037, mode edit, branch genie-build-development (Git folder at 4b40f6fc, confirmed via the repos API), plan plans/12_tuning_iteration.md. Continuation 1: the first run deployed ontology-metric-views and triggered register_metric_views run 402840645815605 but ran out of steps before the eval; this continuation picked up from there. SDK 0.1.14 installed from the released wheel (`__version__` 0.1.14). Module constants match the skill table.

## What was done

* `benchmark.asymptote` over accuracy_history.json first (pre-iteration check): reached=false (5 fix iterations, last deltas [2.3437, 1.5626] pp, threshold 1.71 pp, holdout gap 2.3256 pp), so the full iteration ran.
* Applied tuning_plan_06 action 1 as a metric view comment edit (ladder step 1): Statement Incurred (Original Currency) no-rows edge guidance in the client_statement view. `mv_yaml validate`: 3 files, 0 errors, exit 0.
* ontology-metric-views: bundle deploy dev (source-linked). register_metric_views run 402840645815605 (job 295321043614339): TERMINATED SUCCESS; smoke_test 3/3, cardinality_test 3/3. New comment text confirmed in SHOW CREATE TABLE on crb_we_marine_uat.dev_ethan_lee_published_v2.
* Agents unchanged, so ontology-genie-agents was not redeployed.
* Eval run 01f1fec486ce152d991904f866c596ba (`benchmark.run_eval`, 171 questions) on space 01f1fe8c7eff112eaa2e7537beb90e49, started 2026-12-23T11:32:25Z: tuning 123/128 (0.961, +0.0 pp), holdout 33/43 (0.767, +0.0 pp). Result question_ids were Genie hashes, so benchmark ids were mapped by question text; splits from docs/tuning/splits.json attached.
* After iteration 6, `benchmark.asymptote` returned reached=false, exhausted=true (last deltas [1.5626, 0.0] pp; holdout gap 2.3256 pp vs tolerance 2.0). The tuning accuracy has plateaued; asymptote is blocked solely by the holdout gap.
* Appended iteration 6 to accuracy_history.json, wrote iterations/06.md, marked tuning_plan_06.md applied with the outcome, and wrote tuning_summary.md.

## Findings

* Fixed 1: a-072 (plan 06 target — no-rows edge on Statement Incurred now returns one NULL row instead of empty).
* Regressed 1: x-020 (cross_view, UW year 2026, run variability — was fixed in iteration 5, was failing in iteration 4; plan 06 did not change the claims or policy_loss_ratio views).
* Still failing: benchmark defects a-050, b-112, b-121, x-035 only.
* Net tuning change: 0 (1 fixed, 1 regressed). Same total 123/128.
* Holdout unchanged at 33/43 (numbers only).
* Asymptote exhausted: the owner must write `docs/tuning/owner_acceptance.md` for the gate check to pass.

## Checks

| Check | Result |
|---|---|
| iteration_06 | pass |
| asymptote | fail (exhausted; needs owner_acceptance.md) |
| tuning_summary | pass |
| mv_first | pass (all ladder step 1, no agent changes, exhaustion records []) |
| mv_yaml validate | pass |
| register_metric_views SUCCESS after change | pass (run 402840645815605) |
| bundle validate --strict (metric views) | pass |
| bundle validate --strict (agents) | pass |

## Requests

* owner: write `docs/tuning/owner_acceptance.md` with the asymptote output and a decision to accept the curve (or to append iterations). Holdout gap 2.33 pp > tolerance 2.0 pp is the sole blocker.
* owner: review benchmark defects a-050, b-112, b-121, x-035 (carried from earlier iterations).
