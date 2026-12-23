# Session G1 (wave d4): Record Gate 1 answers

Run 221044510330591, 2026-12-23. Mode: edit. Continuation 0. SDK `genie_ontology_modeled_knowledge_sdk` 0.1.14, installed from the 0.1.14 release wheel.

## Context
* Branch check: Git folder on `genie-build-development`, head 7c42502 (wave d4 sync pulled the owner's "Gate 1 answers" commit, which changed only reviews/gate1-design/round-1/questions.yaml).
* Latest Gate 1 round: round 1 (reviews/gate1-design/round-1/questions.yaml). The earlier run 38903460339659 ended G1 blocked because this sheet was unanswered then.

## Problems
* None. The sheet is complete: `cli.sheet_problems` returned no problems. Sign-off: approve true, answered_by ethan.lee@databricks.com, answered_on 2026-12-22.

## Changes
* Created reviews/decisions.yaml. There was no earlier ledger. It has 21 entries, one per question in round 1, in the same order. Each entry has its source (review, design, round 1, file), answered_by, answered_on and affects.
* confirm_list answers record the included values: source_table_scope has 8 tables, precedents_carry_over has 1 and precedents_not_applicable has 2.
* rationale, depends_on and scope are copied from each question. Where the owner wrote a note, the note is used as the rationale.
* `decisions.requests_from_sheet` found no change requests, so every entry has `status: current`.

## Decisions
* Approved with no change requests, so the session passes and the build can go on to wave d5.
* No question has a `precedent` field, including the two `precedent_seed_cargo_demo_*` questions, so no `precedent` was recorded. A value was not inferred from the question id.
* `cross_system_joins` is not in the sheet: session 23 left it out because there are 0 cross-system joins. Nothing to record for it.
* joins.json files were not edited (plan G task 2).

## Checks
* branch is genie-build-development: pass
* latest Gate 1 round complete (cli.sheet_problems): pass (0 problems)
* ledger validates against decisions.schema.json (Draft 2020-12 with format checker, re-read from the workspace): pass (0 errors)
* ledger re-read equals the built content, has 21 ids matching the sheet's question ids and no duplicates: pass
* decisions.open_requests(ledger): pass (empty)

## Requests
* None.
