# Session 26: Reconcile Against Controls & Gate 2 Review Package

## Scope
Compare the published tables to each reconciliation control by key, explain every mismatch from the data, and write the Gate 2 review round. Runs in parallel with session 28.

## Context
* Inputs: published tables (`docs/plans/de_sources.json` destination), `docs/reconciliation/controls/` (profiles, key mappings), `docs/design/pipeline_design.md` (rule per control), `data-pipelines/RUN_NOTES.md` (rejected rows), `reviews/decisions.yaml`.
* A key matches when every measure is within the control's tolerance (`relative` or `absolute`, whichever is larger). Compare in the control's currency.
* Round number: 1 + the highest existing `reviews/gate2-data/round-<n>/`. Answer sheet schema as in session 23.
* Round 2 and later: read the previous round's answers first, as session 23 does for Gate 1. `continue` resumed at `d5` because Gate 2 was not approved, or was approved with answers that ask for a change, so session G2 did not record that round: if its answers are not in `reviews/decisions.yaml`, append them as plan G task 2 does. Do not ask an answered question again unless the answer created a new choice.
* Read-only SQL. These may be dummy or development data: report numbers as build checks, never as client results.

## Tasks
1. Per control: keys matched, mismatched (by measure), missing on each side; totals both sides; the SQL.
2. For each mismatch group, find the cause from the data (quarantined rows, unmatched joins, currency, timing against `as_of`, rule choice, and for PDF controls `extraction`: a statement that failed or was left out in `docs/reconciliation/controls/<name>_extraction.md`) and the rows involved (counts, not values). For a PDF control, give each mismatched key's `source_file` and `page` from the control table, so the reviewer can open the statement.
3. Write `docs/reconciliation/results.md` (per control summary) and `docs/reconciliation/mismatches/<control>.md` (cause per group).
4. Write `reviews/gate2-data/round-<n>/README.md` and `questions.yaml`: one `finding` per mismatch group on an authoritative control (`recommended` accept / fix / investigate), plus `finding`s for expectation rejections above the design's expectation. Give each `finding` a `changes` entry for its `fix` answer (kind `pipeline`, what to change, the tables). Draft `rationale`, `depends_on` and `scope` on every `choice` and `free_text` question (see plan 23 for the field contract). Round 2+: the README reports each previous request's outcome (from `data-pipelines/README.md` `## Change requests` and the new numbers).
5. Round 2+: set `resolution` on every `requested` Gate 2 entry (`done` with the evidence, `deferred` or `failed` with the reason; `round`, `wave: d7`). `wtw-agentic-de open-requests --gate data` must exit 0.

## Acceptance Criteria
- [ ] Every control has matched / mismatched / missing counts and the SQL.
- [ ] Every mismatch group on an authoritative control has a cause or says it is unexplained, and a `finding` question.
- [ ] `questions.yaml` validates with every answer `null`.
- [ ] Round 2+: the previous round is in the ledger, every requested Gate 2 entry has a `resolution`, and the README reports each outcome.

## Owned Paths
- `docs/reconciliation/results.md`
- `docs/reconciliation/mismatches/**`
- `reviews/gate2-data/**`
- `reviews/decisions.yaml` (round 2+: record the previous round, set resolutions)

## Dependencies
- Session 25: pipeline stable.
