# Session 10a (wave 6): Benchmark questions, view group A

Date: 2026-12-23. Run 805753520535037. Mode: edit. Branch: genie-build-development (checked; no git writes).

## Done

* Wrote `docs/tuning/benchmark/group_a.yml` with 73 single-view questions (a-001 to a-073): 51 on mv_marine_cargo_loss_ratio_claims and 22 on mv_marine_cargo_loss_ratio_client_statement. Every measure and dimension of both views is tagged, and each question has exactly one type tag (simple, breakdown, time, filter, ratio, synonym, edge).
* Ran all 73 expected_sql statements read-only on warehouse 9b2a4bf687b0b607 against crb_we_marine_uat.dev_ethan_lee_published_v2. All 73 SUCCEEDED, and the statement ids are listed in `docs/tuning/benchmark/group_a_notes.md`.
* Checked the saved file by re-loading it with `benchmark.load_questions`. It matches the tested questions exactly. Ran `benchmark.coverage` on the file and recorded the result in the notes.

## Assumptions

* For the 3-view manifest, the first half rounds up to 2 views (claims, client_statement). policy_loss_ratio goes to 10b.
* Agent sample_questions were not read, so the different-wording check against them is not verified. Wording was written from the YAML and the data.

## Open for wave gate

* At the single-file level there are 73 questions (fewer than 100), the cross-view share is 0%, and cross_view is unused. These are expected and are resolved by combining with group_b (10b) and cross_view (10c).
