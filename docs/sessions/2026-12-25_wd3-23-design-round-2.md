# Session 23 (wave d3): design package, Gate 1 round 2

Run 387068054440848, branch genie-build-development-v4 (head 788911cc46d4cba64b39edbb0e161387f7960bf1), 2026-12-25, mode edit, SDK 0.1.16, serverless.

## What happened

* Round 1 (`reviews/gate1-design/round-1/questions.yaml`, run 909590391155733) was approved by ethan.lee@databricks.com on 2026-12-25. All recommendations were accepted except `valuation_date`, answered `claims_valuation_date`. That was the only answer that asked for a change (pipeline, target `t_policy`).
* Recorded all 18 round-1 answers in `reviews/decisions.yaml` (new file, version 1). 17 are `current`, `valuation_date` is `requested` with its `change` and `resolution` (done, round 2, wave d3). The four precedent questions carry `precedent` {project seed_cargo_demo, decision_id}.
* Updated `docs/design/pipeline_design.md`: valuation date = max(`valued_as_of`) of the current rows of `loss_claims_financial_detail` (2026-12-20 today, the same date as the control). New expectations `valuation_date_present` (fail) and `financial_valued_at_valuation_date` (warn). The cargo-only table comment wording is added, `[Q:]` markers are replaced by `[D:]`, expected results are recomputed and there is a new Gate 1 decisions section.
* Wrote `reviews/gate1-design/round-2/`: README.md, questions.yaml, and erd.html + erd.md (from `erd.write` with the ledger).

## Numbers (read-only SQL, today)

* All 447 current financial rows have `valued_as_of` = 2026-12-20.
* Earned premium at 2026-12-20: 2026 = 969,863; portfolio 135,969,863. Incurred 25,233,970, loss ratio 0.1856, 223 claims, 219 policies. Round 1 at the run date gave 983,562 / 135,983,562.
* Control `client_incurred_claims` rerun: 220/220 keys matched and within tolerance on incurred, paid and outstanding (incurred 24,668,994 on both sides).
* The 17 round-1 expectation counts were not rerun this session; they come from round 1 (all 0). The README says so.

## Round 2 questions

* `source_table_scope` (confirm list, listed every round; recommended = round 1 answer).
* `valuation_date_rule` (new choice created by the round 1 answer): latest claims valuation (recommended) or a fixed date.

## Checks

* decisions.yaml validates against decisions.schema.json; it reads back equal to the generated ledger.
* `wtw-agentic-de open-requests --gate design`: exit 0, 0 open requests (design_requests_resolved).
* Round-2 questions.yaml: schema_errors empty. sheet_problems lists only unanswered questions and the empty sign_off. Every answer is null and sign_off is null. Evidence anchors `source-table-scope` and `valuation-date` exist in README.md.
* There are no cross-system joins (docs/joins/joins.json has 0), so the sheet has no cross_system_joins list.

## Assumptions

* The valuation date is read from the data at every run (latest current `valued_as_of`), not hard-coded. Round 2 asks the owner to confirm this (`valuation_date_rule`).
* Rows valued before the latest date are warned about, not dropped.

## Next

The owner answers round 2, signs off, commits, pushes, and runs `wtw-agentic-de continue`.
