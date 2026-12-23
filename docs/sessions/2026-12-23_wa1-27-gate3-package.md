# Session 27 (wave a1): Gate 3 review package

Build run 773534597223331, job 785333219492821, branch `genie-build-development` at d5e2627 (per `.build-status/773534597223331/wave_a1_sync.json`), mode edit, continuation 0. Plan `docs/plans/27_acceptance_package.md`.

## What was done

* Round n = 1: no `reviews/gate3-acceptance/round-*` folder existed.
* Wrote `reviews/gate3-acceptance/round-1/README.md`. It covers the assets built (pipeline, 3 metric views, 23 project and 16 shared DRAFT Pages, 1 Genie Agent), the benchmark score per iteration (tuning 73.4% to 96.1%, holdout 79.1% to 76.7%), the remaining failures by class (4 benchmark defects, 0 ambiguity, 1 run variability), the report simulation (90.6%, 29/32) and the earlier gate answers that shaped the result. It says the dev-data scores are build checks, not client results.
* Wrote `reviews/gate3-acceptance/round-1/questions.yaml` with 9 questions, every answer null:
  * 4 benchmark-defect findings (a-050, b-112, b-121, x-035), each with fix kind `benchmark`.
  * 3 report-simulation findings (r3_t05, r3_t06, r4_t02), each with fix kind `metric_view`.
  * The `publish_pages` choice (yes/no/later), whose text says publishing also makes this project's decisions available to future builds as precedents.
  * An optional `other_changes` free_text.
* The `changes` map contains no `pipeline` change, so no `additive` flag was needed.

## Checks

| Check | Result | Detail |
|---|---|---|
| questions_schema | pass | jsonschema Draft 2020-12 against the SDK `review_questions.schema.json` (src copy): 0 errors |
| answers_null | pass | All 9 answers and all sign_off fields are null; `created` is a quoted string |
| one_question_per_failure | pass | 4 benchmark defects + 0 ambiguity + 3 failed report answers = 7 findings; x-020 (run variability) is covered in the README only |
| evidence_anchors | pass | All 9 evidence anchors match README headings |
| choice_fields | pass | rationale, depends_on and scope are set on publish_pages and other_changes; depends_on names no table, column or catalog |
| changes_map | pass | `decisions.findings_without_fix_change(sheet)` returned `[]` (SDK imported from the src folder; the installed wheel was not on serverless) |

## Assumptions

* Run variability (x-020) is not one of the classes that get a question, so it has none; owners can raise it under `other_changes`.
* `publish_pages` is recommended `later` with scope `project`. Each of its options maps to kind `none`, because publishing is an owner action, not a rework change.
* For r3_t05, the root cause is that broker-office clients have no policies or claims. This was inferred from the benchmark data notes and was not queried in this session, so the recommendation is `investigate`.

## Next

Gate 3: owners answer the round-1 sheet. Then wave a2 (session G3) records the answers, and waves r1 and r2 apply any `fix` changes.
