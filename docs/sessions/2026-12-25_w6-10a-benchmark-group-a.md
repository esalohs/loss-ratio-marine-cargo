# Session 10a (wave 6): Benchmark Questions, View Group A

Run 704719560704888, job 748118729338354, task w6_session, mode edit (allow_execute), continuation 0, 2026-12-25. Status: pass.

The UC skill `genie_build_session_runner` could not be loaded, so the bundle fallback SKILL.md was followed. Skill `ontology-tuning` loaded by name (Genie Code user skill). Branch checked read-only (`.git/HEAD` = refs/heads/genie-build-development-v4). SDK `__version__` 0.1.16 from the released wheel; benchmark constants match the skill table.

## Work done

1. View group A = first ceil(3/2) = 2 views of the manifest sorted by name: `mv_marine_cargo_loss_ratio_claim_financials`, `mv_marine_cargo_loss_ratio_excluded_records` (assumption, see below).
2. Wrote `docs/tuning/benchmark/group_a.yml`: 51 questions `a-001`..`a-051` (35 claim_financials, 16 excluded_records), tokenized `MEASURE()` SQL, types simple/breakdown/filter/time/ratio/synonym/edge, every measure and dimension of both views tagged. Agent sample questions avoided; agent instructions not read.
3. Ran every `expected_sql` read-only (rendered with `docs/registration/resolved_target.json`, Statement Execution API, target warehouse) from the written file: 51/51 SUCCEEDED.
4. `benchmark.coverage` on the own file: no per-view, measure, dimension, type-tag, SQL or unknown-name problems; only set-level problems (51 < 100 total, 0% cross-view, cross_view type unused), which the combined set with 10b/10c resolves. Recorded in `group_a_notes.md`.

## Assumptions and notes

* Odd view count: the middle view (`excluded_records`) is in group A. If 10b also covers it, the overlap is harmless; if 10b takes only `policy`, all views are still covered.
* `excluded_records` has 0 rows today; its questions return 0, NULL or no rows but the SQL is valid.

## Checks

| Check | Result |
| --- | --- |
| expected_sql_runs (51/51 SUCCEEDED) | pass |
| coverage own file (view/measure/dimension/type tags) | pass (set-level gaps expected) |
| written file equals generated YAML, loads with benchmark.load_questions | pass |

## Files

* docs/tuning/benchmark/group_a.yml (new)
* docs/tuning/benchmark/group_a_notes.md (new)

No assets changed. No Git command, no memory write, no deploy.
