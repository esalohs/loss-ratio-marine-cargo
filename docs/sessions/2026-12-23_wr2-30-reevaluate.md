# Session 30 (wave r2): Redeploy, re-evaluate, write the confirm round

Build run 860954589205547, job 785333219492821, task wr2_session, branch `genie-build-development` at 6f1678e (read-only check), mode edit (allow_execute, allow_deploy), continuation 0. SDK `genie_ontology_modeled_knowledge_sdk` 0.1.14 from the releases volume.

## What was done

Session 29 (wave r1) changed 7 requests: 4 benchmark fixes, 2 metric view additions, 1 deferred. No pipeline requests were done, so no pipeline redeploy or reconciliation check.

### 1. Metric views

* `bundle validate --strict --target dev` (ontology-metric-views): Validation OK.
* `bundle deploy --target dev`: source-linked, 0 files uploaded, 1 resource unchanged.
* `bundle run register_metric_views --target dev`: run 556241789739483, TERMINATED SUCCESS (15:50:54-15:53:30 UTC). generate_manifest 3 views 0 warnings; ensure_schema existed; smoke_test 3/3; cardinality_test 3/3.
* Independent check: `information_schema.tables` last altered 15:52:23 UTC; claims 32 cols, client_statement 8, policy_loss_ratio 31. `MEASURE(Clients Without Claims)` = 1; `FX Rate to USD` values 1.00/1.09/1.27.
* Updated `docs/registration/registration_results.md` with the rework re-registration section.

### 2. Pages

No `page` request was done. `wtw-agentic-de link-domain --dry-run` wrote `docs/pages/domain_links.md` and `docs/pages/domain_membership.md` (12 links planned, 0 errors). Live linking not approved for this session.

### 3. Agents

* `geniespace render agents .rendered --params ../docs/registration/resolved_target.json --check`: exit 0, 3 identifiers resolve, 171 benchmarks.
* `bundle validate --strict --target dev` (ontology-genie-agents): Validation OK.
* `bundle deploy --target dev`: source-linked, 0 files uploaded, 1 resource unchanged. Space `01f1fe8c7eff112eaa2e7537beb90e49`.
* Probe 1: sample question (gross loss ratio excl GA by UW year) — COMPLETED, SUCCEEDED, 6 rows.
* Probe 2: "How many clients have no claims on any of their policies?" — COMPLETED, SUCCEEDED, 1 row (1). Uses `MEASURE(Clients Without Claims)`.

### 4. Benchmark evaluation

Eval run `01f1fee9aad21e5cade10a37a154339a`, started 2026-12-23T15:58:17Z, 171 questions, status DONE.

| Split | Before (iter 6) | After (rework) | Delta |
|---|---|---|---|
| Tuning | 123/128 (96.1%) | 123/128 (96.1%) | 0.0 pp |
| Holdout | 33/43 (76.7%) | 34/43 (79.1%) | +2.3 pp |

Changes: x-020 (run variability) now passes; a-023 now fails (regression from FX Rate to USD dimension). The 4 benchmark-fixed questions (a-050, b-112, b-121, x-035) still fail with corrected expectations.

Appended `rework_round_1` entry to `docs/tuning/accuracy_history.json`.

### 5. Report simulation rerun

All 32 ground-truth SQL files rerun SUCCEEDED. 4 new Genie conversations (R1 `01f1feea36b31ae5a3f2eeb6c9debf1d`, R2 `01f1feea36c6197b84c32a2d573e1746`, R3 `01f1feea3769178cb42a26e65231ae1a`, R4 `01f1feea36d61ffdbcdf0cff0904017c`).

| Report | Before | After | Delta |
|---|---|---|---|
| R1 | 8/8 (100%) | 8/8 (100%) | — |
| R2 | 8/8 (100%) | 8/8 (100%) | — |
| R3 | 6/8 (75%) | 7/8 (87.5%) | +12.5% |
| R4 | 7/8 (87.5%) | 8/8 (100%) | +12.5% |
| Overall | 29/32 (90.6%) | 31/32 (96.9%) | +6.3% |

Fixed: r3_t06 (Clients Without Claims), r4_t02 (FX Rate to USD). Still failing: r3_t05 (broker offices, deferred). Report regressions: 0. No tuning files or agent instructions were read.

Updated `docs/evaluation/report_simulation_results.md` and `docs/rework/round-1/results.md`.

### 6. Compare and write round 2

`needs_full_round(before=96.09, after=96.09, newly_failing_reports=0, threshold=2.0)` = false. Wrote short confirm round `reviews/gate3-acceptance/round-2/` (4 findings + 1 free_text, all answers null, `findings_without_fix_change` = []). The README says scores are build checks on development data.

## Checks

| Check | Result | Detail |
|---|---|---|
| reevaluated | pass | Metric views deployed and registered SUCCESS; agent probed 2/2 SUCCEEDED; benchmark eval completed; report simulation rerun 32/32 ground-truth SUCCEEDED |
| pipeline_additive | skipped | No pipeline request done |
| confirm_round | pass | `needs_full_round` = false; short confirm round written; 5 questions, all answers null; `findings_without_fix_change` = [] |
| bundle validate (ontology-metric-views, dev) | pass | Validation OK |
| bundle validate (ontology-genie-agents, dev) | pass | Validation OK |

## Files changed

* docs/registration/registration_results.md (rework re-registration section)
* docs/tuning/accuracy_history.json (rework_round_1 entry)
* docs/evaluation/report_simulation_results.md (rework rerun section)
* docs/rework/round-1/results.md (re-evaluation section)
* docs/pages/domain_links.md (link-domain dry run)
* docs/pages/domain_membership.md (link-domain dry run)
* reviews/gate3-acceptance/round-2/README.md
* reviews/gate3-acceptance/round-2/questions.yaml

## Requests

None.
