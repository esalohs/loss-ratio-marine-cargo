# Sessions G1, G2, G3, G3F: Record a Gate

## Scope
The build stops at each gate until the owners sign off. This session reads the latest answer sheet for its gate: if it is not complete it stops the build; if it is, it records the answers, approved or not, so later sessions use them. G3F (wave `a3`, after the Gate 3 rework) records the confirm round and writes the build summary.

## Context
* Gate per session: G1 `reviews/gate1-design/`, G2 `reviews/gate2-data/`, G3 and G3F `reviews/gate3-acceptance/`. Latest round = highest `round-<n>/questions.yaml`.
* Complete means the same as `wtw-agentic-de review`: the sheet validates; every required question is answered; a `choice` answer is an option or `other` with a note; a `data_gap` answered `provided` has a location; `sign_off` has `approve` (true or false), `answered_by` and `answered_on`.
* Ledger: `reviews/decisions.yaml` (`decisions.schema.json`). Append, never rewrite: an answer that changes an earlier decision gets `supersedes` with the earlier id. An answer already recorded for the same round is not appended again.
* Change requests: the sheet's `changes` map (per question, answer -> `{kind, description, targets, additive}`) says which answers ask for a change. `genie_ontology_modeled_knowledge_sdk.decisions.requests_from_sheet(sheet)` returns them (kind `none` excluded). Their entries get `status: requested` and that `change`; every other entry gets `status: current`.
* `approve: false` and change requests (approved or not, at every gate) are handled by `wtw-agentic-de continue`, which reruns the build for another round (Gate 1 from `d3`, Gate 2 from `d5`, Gate 3 from `a2`: this wave records, then `r1` applies the requests and `r2` writes the confirm round); this session only records.

## Tasks
1. Find the latest round for the gate. If there is none, or it is incomplete: change nothing and end `blocked` with "awaiting Gate N review: <path>" and the open items. G3F only: if the latest round is the one G3 already recorded (wave `r2` wrote no new round), skip to task 4.
2. Append, whether `approve` is `true` or `false`, one decision per answered question to `reviews/decisions.yaml`: `id`, `question`, `answer` (plus `note` when given), `answered_by`, `answered_on`, `affects`, and `source: {kind: review, gate: <design|data|acceptance>, round: <n>, file: reviews/<gate folder>/round-<n>/questions.yaml}`. For a `confirm_list` the `answer` is the list of included `value`s (G1: `source_table_scope` and `cross_system_joins`, whose values are join ids). Add `status` and, for requests, `change` (see Context). Copy the final `rationale`, `depends_on` and `scope` from each question into its decision entry; when the owner edited or added a `note`, that wins over the drafted `rationale`. When the question carries `precedent`, copy it as `precedent: {project, decision_id}`. Validate the ledger. Do not edit any `joins.json`: the diagram reads Gate 1 outcomes from the ledger when it is drawn.
3. G3 only: write `docs/rework/round-<n>/requests.md`: one row per `requested` entry of this round (id, kind, description, targets, additive), or "no change requests". Then end: `pass` when approved without requests (the build summary is written in wave `a3`); `blocked` with "Gate 3 not approved, but no answer asks for a change: answer fix on a finding (with its changes entry) or set approve: true, then run wtw-agentic-de continue" when `approve` is `false` and there are no requests; `pass` when there are requests (waves `r1` and `r2` act on them).
   G1 and G2: when `approve` is `false`, end `blocked` with "Gate N not approved: run wtw-agentic-de continue" after recording. (`continue` normally resumes at `d3` / `d5` before G1 / G2 see a rejected round; sessions 23 and 26 then record it, as task 2 here.)
4. G3F only: run `wtw-agentic-de check-gate3`; exit 3 = end blocked with its message. Then check `wtw-agentic-de open-requests --gate acceptance` exits 0 (end blocked with its output if not). Generate the final diagram, in Python: `genie_ontology_modeled_knowledge_sdk.erd.write([<docs/data_profiles/joins.json and docs/joins/joins.json, the ones that exist>], "docs/erd", decisions="reviews/decisions.yaml", root=".")`. It writes `docs/erd/erd.html` and `docs/erd/erd.md`, with the joins confirmed or rejected at Gate 1 marked and who answered; if it refuses a file, end blocked naming the file and problem. Do not draw a diagram by hand.
5. G3F only: write `docs/LESSONS.md` from the fixed template (at most 10 lessons, about one page, no data or identifiers). Run `wtw-agentic-de publish-lessons --dry-run` to validate; fix the file until it passes.
6. G3F only: write `docs/BUILD_SUMMARY.md`: links to every deployed asset (pipeline, transform and published tables, metric views, Pages, Genie Agent), every review round with its outcome, every change request with its resolution (from the ledger and `docs/rework/round-<n>/results.md`), SDK and genie-build-waves versions, and the build run id. Include the content of `docs/erd/erd.md` as its `## Entity-relationship diagram` section (it links `erd.html`; make that link `erd/erd.html`, relative to `docs/`). End it with a `## Next steps` section holding the output of `wtw-agentic-de next-steps` in a code block, unchanged (the same block `continue` / `build -f` print after the last wave). Do not run `publish-lessons` or `publish-pages` without `--dry-run`: nothing is published automatically.

## Acceptance Criteria
- [ ] Blocked when the sheet is not complete, with nothing changed.
- [ ] Approved or not: every answered question is in the ledger, change requests are `requested` with their `change`, and the ledger validates.
- [ ] G3: `docs/rework/round-<n>/requests.md` lists the requests or says there are none.
- [ ] G3F: `wtw-agentic-de check-gate3` exits 0.
- [ ] G3F: `docs/LESSONS.md` exists and `wtw-agentic-de publish-lessons --dry-run` exits 0.
- [ ] G3F: `docs/BUILD_SUMMARY.md` links every asset, every round and every change request with its resolution.
- [ ] G3F: `docs/erd/erd.html` and `erd.md` are generated, and `BUILD_SUMMARY.md` has the diagram section linking `erd/erd.html`.
- [ ] G3F: `BUILD_SUMMARY.md` ends with `## Next steps` holding the `wtw-agentic-de next-steps` output; nothing was published.

## Owned Paths
- `reviews/decisions.yaml`
- `docs/rework/**` (G3)
- `docs/LESSONS.md` (G3F)
- `docs/BUILD_SUMMARY.md` (G3F)
- `docs/erd/**` (G3F)

## Dependencies
- G1: session 23. G2: session 26. G3: session 27. G3F: session 30.
