# Session 29: Gate 3 Rework: Apply the Change Requests

## Scope
Wave `a2` recorded the latest Gate 3 round. Every answer that asks for a change (a `fix` on a finding, or a choice option with a `changes` entry) is a `requested` entry in `reviews/decisions.yaml`. This session makes those changes in the files and records an outcome for each one. Deploying, registering and re-evaluating are session 30's job (wave `r2`).

## Context
* Open requests: `wtw-agentic-de open-requests --gate acceptance` lists them (`open: <id> [kind] description (targets) - acceptance round <n>`) and exits 1 while any is open. In Python: `genie_ontology_modeled_knowledge_sdk.decisions.open_requests(load_ledger("reviews/decisions.yaml"), gate="acceptance")`.
* Round `<n>` = the round of those entries; `docs/rework/round-<n>/requests.md` (written by G3) lists them.
* Each entry's `change` has `kind` (`metric_view`, `benchmark`, `agent`, `page`, `pipeline`, `none`), `description`, `targets` (files, views, measures or question ids) and, for `pipeline`, `additive` (true when it only adds columns or tables and changes no existing value).
* Ledger rule: append, never rewrite earlier entries. The resolution is set on the `requested` entry itself: `resolution: {outcome: done | deferred | failed, evidence: <text>, round: <n>, wave: r1}`. This is the one in-place edit allowed.
* The MV-first ladder from session 12 applies: a fix that can be made in a metric view is made there, not in agent instructions.

## Tasks
1. List the open requests. If there are none, write `docs/rework/round-<n>/results.md` saying "no change requests; nothing changed" (use the latest Gate 3 round as `<n>`), change nothing else and end `pass`.
2. For each request, make the change by kind:
   * `metric_view`: edit the YAML under `ontology-metric-views/metric_views/` (new measure, dimension, comment, synonym or source column), rebuild `manifest.json` with `genie_ontology_modeled_knowledge_sdk.manifest`, and validate with `python -m genie_ontology_modeled_knowledge_sdk.mv_yaml validate ontology-metric-views/metric_views`. A column missing from the published tables makes this a `pipeline` request as well: say so in the evidence.
   * `benchmark`: edit the expected answer or SQL in `docs/tuning/benchmark/`, with a comment that cites the decision id. Do not change the question unless the request says to.
   * `agent`: edit instructions or sample questions in `ontology-genie-agents/agents/` only when the MV-first ladder is exhausted for this failure; write which steps were exhausted in the evidence. Render with `--check`.
   * `page`: edit the glossary term under `docs/semantics/` and check it with `parse_glossary`.
   * `pipeline`, `additive: true`: edit `data-pipelines/` (new column or table only; no change to an existing expression, filter, join or key) and run `bundle validate --strict --target dev` from `data-pipelines/`. Session 30 runs the pipeline and checks the totals.
   * `pipeline`, not additive: change nothing. Outcome `deferred`, evidence "changes reconciled data: needs a Gate 2 round".
   * `none` or unclear: change nothing. Outcome `deferred` with the reason.
3. Set each entry's `resolution`: `done` (evidence: the files and what changed), `deferred` (the reason) or `failed` (the error). Validate the ledger against `decisions.schema.json`.
4. Write `docs/rework/round-<n>/results.md`: one row per request with id, kind, outcome, files changed and evidence.
5. Run `wtw-agentic-de open-requests --gate acceptance` and check it exits 0.

## Acceptance Criteria
- [ ] Every Gate 3 `requested` entry has a `resolution`; `open-requests --gate acceptance` exits 0.
- [ ] `results.md` has one row per request, or says there were none.
- [ ] Changed metric view YAML validates and `manifest.json` lists every YAML.
- [ ] No file outside a done request's targets changed; nothing was deployed.

## Owned Paths
- `ontology-metric-views/metric_views/**`
- `docs/tuning/benchmark/**`
- `ontology-genie-agents/agents/**`
- `docs/semantics/**`
- `data-pipelines/**`
- `docs/rework/**`
- `reviews/decisions.yaml` (resolutions only)

## Dependencies
- Session G3 (wave `a2`): the recorded round and `docs/rework/round-<n>/requests.md`.
