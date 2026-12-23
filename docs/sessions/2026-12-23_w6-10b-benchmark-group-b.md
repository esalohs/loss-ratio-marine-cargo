# Session 10b (wave 6): Benchmark Questions, View Group B

Build run 805753520535037, job 785333219492821, task w6_session, branch `genie-build-development` (checked read-only), continuation 0. Mode edit with allow_execute. Skill `ontology-tuning` loaded by name. SDK wheel 0.1.14 installed from the releases volume; `__version__` = `0.1.14`; `benchmark` constants match the skill table. No Git commands, no deploys.

## Work

1. Group split: the metric view manifest has 3 views. Sorted by name, the first half (`n // 2` = 1) is group A (`mv_marine_cargo_loss_ratio_claims`); group B is `mv_marine_cargo_loss_ratio_client_statement` and `mv_marine_cargo_loss_ratio_policy_loss_ratio`. If 10a takes 2 views instead, client_statement is covered twice, which does no harm; no view is left out.
2. Wrote `docs/tuning/benchmark/group_b.yml`: 48 single-view questions (client_statement 16, b-001 to b-016; policy_loss_ratio 32, b-101 to b-132), tagged per the skill schema, `expected_sql` tokenized with `${target_catalog}.${target_schema}` and `MEASURE()`.
3. Ran every `expected_sql` read-only on the project warehouse, rendered to the resolved target (`docs/registration/resolved_target.json`). Then reloaded the file with `benchmark.load_questions`, confirmed it matches the tested set (0 differences) and ran every statement again from the file: 48 of 48 SUCCEEDED, all returned rows.
4. Ran `benchmark.coverage` on the file against the two group B YAMLs: 16 and 32 questions per view (minimum 12), every one of the 22 measures and 16 dimensions tagged, all types except `cross_view` used. The remaining problems are set-level: total under 100, cross-view share 0%, `cross_view` type unused. They belong to the combined set (10a, 10c, wave gate).
5. Wrote `docs/tuning/benchmark/group_b_notes.md`: the statement state of each id, coverage results and data notes. Checked the notes table against the run results: 48 rows match.

## Decisions

* Questions avoid measure display names in `synonym` questions (for example GWP at our share, claims ratio, policy year, year of account, reserve, assured, as-at date). Agent instructions and sample questions were not read (plan 10).
* Statement amounts are in original currency, so every amount question on that view groups or filters by `Original Currency`.

## Checks

| Check | Result |
|---|---|
| expected_sql_runs (48/48 SUCCEEDED, rerun from file) | pass |
| file reload matches tested set | pass |
| coverage, per-view minimum and measure/dimension tagging for group B | pass |
| coverage, set-level (total, cross-view share, cross_view type) | not applicable to this file; wave gate checks the combined set |

## Notes for other sessions

* At check time, `group_a.yml` and `cross_view.yml` existed but did not load as question lists yet (10a/10c still writing), so the combined coverage was not run here. The `b-` ids cannot clash with `a-`/`x-`.

## Files

* `docs/tuning/benchmark/group_b.yml`
* `docs/tuning/benchmark/group_b_notes.md`
