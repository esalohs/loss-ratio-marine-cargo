# Session 17 (wave 13) — re-validation after owner acceptance

Build run 773534597223331 (partial re-run of wave 13, started 2026-12-23T14:03:47Z), mode edit, continuation 0. Branch genie-build-development confirmed via the repos API (head b30d99c, the owner-acceptance commit pulled by the wave 13 sync).

## Situation

Session 17 already completed in build run 805753520535037 (status pass, summary `2026-12-23_w13-17-tuning-plan-06-summary.md`): tuning_plan_06 applied, metric views redeployed and re-registered (run 402840645815605), evaluation run 01f1fec486ce152d991904f866c596ba (started 11:32:25Z) appended as history entry 6, iterations/06.md and tuning_summary.md written. Its only failed check was `asymptote` (exhausted, holdout gap 2.33 pp > 2.0 pp), waiting on the owner. The owner has since committed `docs/tuning/owner_acceptance.md` (esalohs, 2026-12-23).

## Decision

Treated as "session already done": no new tuning plan, no redeploy, no re-registration and no new evaluation. A fresh evaluation would append an 8th history entry and change the curve and `asymptote` output that the owner explicitly accepted (7 entries). Consequently the iteration 6 evaluation predates this build run; it was run by the previous build run of this same session.

## Checks (run in this session)

* `benchmark.asymptote` (SDK 0.1.14) over accuracy_history.json, 7 entries: `{"reached": false, "reason": "holdout accuracy is 2.3256 pp below its best (tolerance 2.0); 6 tuning plans applied without reaching the asymptote", "fix_iterations": 6, "last_deltas_pp": [1.5626, 0.0], "holdout_gap_pp": 2.3256, "exhausted": true, "threshold_pp": 1.71, "noise_pp": 1.71}` — identical to the output recorded in owner_acceptance.md.
* owner_acceptance.md exists, with date, accepted asymptote output, curve and reasons.
* `benchmark coverage` on docs/tuning/benchmark: exit 0 (171 questions, 29.2% cross-view).
* MV-first: tuning plans 01-06 contain only ladder step 1 actions; agent file `marine_cargo_loss_ratio_agent.geniespace.json` last modified 05:22:51Z, before the baseline evaluation (05:24Z); no agent instruction or example SQL changes, so no exhaustion records needed.
* `bundle validate --strict --target dev`: ontology-metric-views OK, ontology-genie-agents OK.

## Changes

* docs/tuning/tuning_summary.md: Result section now records the owner's acceptance instead of saying the owner must write it.

## Requests

* Owner (normal, carried over): review benchmark defects a-050, b-112, b-121, x-035.
