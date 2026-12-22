# Session 27: Gate 3 Acceptance Review Package

## Scope
After tuning and the report simulation, write the Gate 3 review round: what was built, how it scored, and the questions the business owners must answer before the build is accepted.

## Context
* Inputs: `docs/tuning/` (iteration results, remaining failures and their classes), `docs/evaluation/` (report simulation), benchmark results, `docs/registration/`, `reviews/decisions.yaml` (earlier gates).
* Round number: 1 + the highest existing `reviews/gate3-acceptance/round-<n>/`. Answer sheet schema as in session 23.
* Benchmark scores on development or dummy data are build checks, not client results: say so in the README.

## Tasks
1. Write `reviews/gate3-acceptance/round-<n>/README.md`: assets built (metric views, Pages, Genie Agent), benchmark score per iteration, remaining failures by class, report-simulation results, and every earlier gate answer that shaped the result.
2. Write `questions.yaml`: a `choice` per remaining failure classed ambiguity (which reading is right), a `finding` per benchmark defect (fix the benchmark or accept), a `finding` per failed report-simulation answer, a `free_text` for anything else the owners want changed, and a `choice` id `publish_pages` with options `yes`, `no`, `later` (its text must say publishing also makes this project's decisions available to future builds as precedents). Draft `rationale`, `depends_on` and `scope` on every `choice` and `free_text` question (see plan 23 for the field contract).
3. Add the `changes` map: for each `finding`, an entry for its `fix` answer; for each `choice` option that needs a build change, an entry for that option. Each entry: `kind` (`metric_view`, `benchmark`, `agent`, `page`, `pipeline`, `none`), `description` (what the rework will change), `targets` (files, views, measures or question ids) and, for `pipeline`, `additive` (true only when it adds columns or tables and changes no reconciled total or row count). These are what waves `r1` and `r2` build when the owners pick that answer.
4. Validate the sheet, and check `genie_ontology_modeled_knowledge_sdk.decisions.findings_without_fix_change(sheet)` returns `[]`.

## Acceptance Criteria
- [ ] Every remaining failure classed ambiguity or benchmark defect, and every failed report-simulation answer, has a question.
- [ ] `questions.yaml` validates with every answer `null`.
- [ ] Every `finding` and every change-asking `choice` option has a `changes` entry.

## Owned Paths
- `reviews/gate3-acceptance/**`

## Dependencies
- Session 18: report simulation. (After a rework, round n+1 is written by session 30, not this session.)
