# Session 11 (wave 7): Benchmark Baseline

Build run 805753520535037, job 785333219492821, task w7_session, branch `genie-build-development` (head eb137c1), continuation 0. Mode edit. Skill `ontology-tuning`. SDK 0.1.14 from the releases volume. No Git writes.

## What was done

* `load_question_set(docs/tuning/benchmark)`: 171 questions (a 73, b 48, x 50). `coverage` had no problems; the cross-view share is 0.29.
* `assign_splits(holdout=0.2)`: 128 tuning and 43 holdout, written to `docs/tuning/splits.json`.
* All 171 questions were added to `ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json` as `benchmarks` (`to_space_benchmarks`). The file is still tokenized and `validate_space` returns no errors. It was written with the workspace import API (RAW), and the read-back sha256 matches `space_to_json`.
* `geniespace render agents .rendered --params ../docs/registration/resolved_target.json --check` exited 0 (in-process).
* `bundle validate --strict --target dev` passed for ontology-genie-agents and ontology-metric-views. `bundle deploy --target dev` for ontology-genie-agents updated `genie_spaces.marine_cargo_loss_ratio_agent`: space 01f1fe8c7eff112eaa2e7537beb90e49 was updated in place and holds 171 benchmark questions.
* Baseline eval run 01f1fe910f1a1ae195523e756e1a8856, started 2026-12-23T05:24:00.150306+00:00, after the build start of 03:57:06Z. Tuning 94/128 = 0.734, which is at or above ACCURACY_GATE. Holdout 34/43 = 0.791. unit_mismatch 0, needs_review 1 (on the tuning split), errors 0.
* Wrote `docs/tuning/accuracy_history.json` (baseline entry) and `docs/tuning/iterations/00_baseline.md` (write_iteration_md, plus the scoring definition, a breakdown and the evaluation method).
* Wrote `docs/tuning/tuning_plan_01.md`. It covers all 34 tuning failures, each with one category and ladder step 1 (MV-first). No agent-layer actions are planned. It cites no holdout question.
* `asymptote`: not reached (no plans applied yet).

## Assumptions

* The benchmarks include the holdout questions, following the skill and SDK. Plan 11 task 2 says "tuning-split". Benchmarks do not feed answers to Genie, and loading both splits lets one run score both.

## For the owner

* Benchmark defects (frozen, not tuned): a-023, a-050 and b-121 (see tuning_plan_01.md).
* Client Name is still exposed in all three views (carried over from session 05).
