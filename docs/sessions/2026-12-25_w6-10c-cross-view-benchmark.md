# Session 10c (wave 6): Benchmark Questions, Cross-View

Run 704719560704888, mode `edit` with read-only execution, branch `genie-build-development-v4` (Git folder on that branch, checked read-only from `.git/HEAD`). No Git commands, no deploys.

## What was done

* Loaded the `ontology-tuning` Genie Code skill by name; installed SDK wheel 0.1.16 (`__version__` 0.1.16). Protocol constants in the module match the skill table (100/498, 12 per view, 25% cross-view, 8 question types).
* Read plan 10, PROJECT_MEMORY, the three metric view YAMLs and the manifest, and `docs/registration/resolved_target.json` (session 06 / 09 outputs).
* Wrote `docs/tuning/benchmark/cross_view.yml`: 45 questions `x-001`..`x-045`, all `type:cross_view`, each with two or three `view:` tags and view-qualified `measure:` / `dimension:` tags. Themes: policy vs claim reconciliation (claim count, paid, outstanding, recoveries, incurred by year, class, policy), loss ratio with open claims, currency mix of incurred vs earned premium, native-currency amounts, frequency and severity, client concentration, policy-level drill-downs, maturity splits, valuation date check, year-over-year trend, and data quality exceptions against policies and claims (3 questions touch all three views).
* Expected SQL aggregates each view separately with `MEASURE()` and joins the results on shared keys, so premium (policy grain) is never fanned out over claim rows. Tokenized with `${target_catalog}.${target_schema}`.
* Ran all 45 statements read-only on the build warehouse: 45 SUCCEEDED (statement ids in `cross_view_notes.md`).
* Ran `benchmark.coverage` on the file: every measure and dimension of all three views tagged; set-level problems only (count, excluded_records per-view count, other types), which 10a/10b cover.

## Findings

* Policy and claim views reconcile exactly: claim counts per year, paid total (25,158,569.99 USD), and incurred per policy (x-039 returns no differing policy). One valuation date across both views.
* `excluded_records` is empty, so x-027/x-028/x-029 return 0 rows today; their SQL is still valid and will test the agent's handling of empty results.
* Combined with `group_a.yml` (51) the set had 96 questions and a 0.469 cross-view share when checked; `group_b.yml` was not yet a question list. The wave gate checks the final combined set.

## Files

* `docs/tuning/benchmark/cross_view.yml` (new)
* `docs/tuning/benchmark/cross_view_notes.md` (new)

## Checks

| Check | Result |
|---|---|
| `benchmark.load_questions` parses file | pass (45) |
| every expected_sql SUCCEEDED | pass (45/45) |
| `benchmark.coverage` own file | run; set-level problems only, all measures and dimensions tagged |

## Requests

None.
