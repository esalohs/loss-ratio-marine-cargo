# Session 10b (wave 6): Benchmark Questions, View Group B

* Date: 2026-12-25
* Run: job 748118729338354, run 704719560704888, task w6_session, continuation 0
* Branch: genie-build-development-v4 (Git folder head b94f6ab1c5ac60653dd64aecd1cff054037bc2a9, checked read-only)
* Mode: edit, execute allowed, no deploy
* Plan: docs/plans/plans/10_benchmark_authoring.md (tasks 1-4 for group B)
* Skills: genie-build-session-runner (bundle fallback; UC skill did not load), ontology-tuning
* SDK: genie_ontology_modeled_knowledge_sdk 0.1.16
* Status: pass

## What was done

1. Read the manifest: 3 views by name. Group B = `mv_marine_cargo_loss_ratio_excluded_records` and `mv_marine_cargo_loss_ratio_policy` (second half; middle view assigned to B).
2. Wrote `docs/tuning/benchmark/group_b.yml`: 51 single-view questions (policy 35, ids b-001..b-035; excluded_records 16, ids b-101..b-116). Each has type, view, measure and dimension tags and tokenized `MEASURE()` SQL. No split is pinned.
3. Rendered the tokens to `crb_we_marine_uat.dev_ethan_lee_marine_cargo_published` and ran every expected_sql read-only on warehouse 9b2a4bf687b0b607: 51 of 51 SUCCEEDED. The states and statement ids are in `docs/tuning/benchmark/group_b_notes.md`.
4. Ran `benchmark.coverage` on this file against the two group B view YAMLs:
   * Per view: 35 and 16 (minimum 12).
   * All 19 measures and 17 dimensions are tagged.
   * Seven types are used.
   * The remaining problems are set-level only: fewer than 100 questions, 0% cross-view, and the cross_view type is unused. The combined set resolves these at the wave gate.

## Checks

* `load_questions` parsed the workspace file: 51 questions, 51 unique ids, all `b-` prefixed. The file content matches the validated copy byte for byte.
* Notes list every id with state SUCCEEDED (51 of 51).

## Assumptions and open items

* View split: floor(3/2) = 1 view for group A, so excluded_records is in B. If 10a also covers it, the overlap is harmless.
* The excluded_records view has 0 rows today, so its questions return empty or zero results. They are still valid benchmark questions.
* The combined total needs at least 100 questions, with at least 25% cross-view from cross_view.yml (session 10c).

## Files changed

* docs/tuning/benchmark/group_b.yml
* docs/tuning/benchmark/group_b_notes.md
* docs/sessions/2026-12-25_w6-10b-benchmark-group-b.md
* .build-status/704719560704888/10b.json
