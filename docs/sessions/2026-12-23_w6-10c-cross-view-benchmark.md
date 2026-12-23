# Session 10c (wave 6): cross-view benchmark questions

Date: 2026-12-23. Build run 805753520535037, mode edit, branch genie-build-development.

## What was done

* Wrote `docs/tuning/benchmark/cross_view.yml` with 50 cross-view questions (`x-001` to `x-050`). Each one combines two or more of the marine_cargo_loss_ratio metric views (claims, client_statement, policy_loss_ratio) through per-view CTEs joined on shared dimensions. The SQL is tokenized with `${target_catalog}.${target_schema}`.
* Wrote `docs/tuning/benchmark/cross_view_notes.md` with the statement state and statement id for every question, plus the coverage result for this file.

## Checks

* expected_sql_runs: the SQL was read back from the saved file, rendered to `crb_we_marine_uat.dev_ethan_lee_published_v2` and run read-only on warehouse 9b2a4bf687b0b607. 50 of 50 SUCCEEDED. One question, `x-035` (reconciliation breaks), returns 0 rows on purpose.
* File integrity: `benchmark.load_questions` (SDK 0.1.14) parsed 50 unique ids. Question text, SQL and tags match the pre-run set exactly. The notes table was re-parsed and matches all 50 ids and statement ids.
* coverage (this file only): claims 46, client_statement 14, policy_loss_ratio 42 questions. Cross-view share is 1.0. Every measure and dimension of all three views is tagged. The remaining problems are expected and are checked by the gate on the combined set:
  * the total is under 100;
  * the non-cross_view types are missing (they come from 10a and 10b).
* Id collisions: none against the current `group_a.yml` (73 ids) and `group_b.yml` (48 ids; session 10b was still in progress).

## Changes during the session

* An earlier `x-029` (policies expiring later with open claims) returned no rows. It was replaced with a non-empty open-claims-by-policy question.
* Added `x-049` and `x-050` so the policy view's Claim Count, Net Incurred, ex-General Average and General Average Incurred measures, and the claims view's `Is General Average` dimension, are covered.

## Not done / for later sessions

* The combined benchmark_coverage gate (totals and all question types) is left to the wave gate, after 10a and 10b finish.
* No plans, manifest, INDEX.md, PROJECT_MEMORY.md or Git operations were touched.
