# Session 30: Gate 3 Rework: Redeploy, Re-evaluate, Write the Confirm Round

## Scope
After session 29 changed the files, put the changes live, measure them against round `<n>`, and write Gate 3 round `<n+1>` so the owners can accept the outcomes. When session 29 did nothing, this session does nothing.

## Context
* `docs/rework/round-<n>/results.md` (session 29): the requests and outcomes. Requests with outcome `done` are the ones to deploy and measure.
* Round `<n>` scores: `docs/tuning/accuracy_history.json` (latest entry), `docs/evaluation/report_simulation_results.md`, and the round `<n>` README under `reviews/gate3-acceptance/`.
* Regression threshold: `gates.acceptance.regression_pp` in `project.yaml` (next to `sdk_config.json`), default 2 percentage points; read it with `genie_ontology_modeled_knowledge_sdk.decisions.regression_pp(".")`.
* Deploy only the `dev` target of `data-pipelines/`, `ontology-metric-views/` and `ontology-genie-agents/`, and only when a done request touched them.

## Tasks
1. If no request has outcome `done`: append "re-evaluation: nothing to redeploy; no new round" to `results.md`, write no round, and end `pass`. (Deferred and failed requests are still listed in `docs/BUILD_SUMMARY.md` by wave `a3`.)
2. Pipeline (only when a done `pipeline` request exists): from `data-pipelines/`, `bundle deploy --target dev`, then run the pipeline once (runtime target `de_pipeline`) and wait. Rerun the reconciliation SQL from `docs/reconciliation/results.md` and count the rows of every published table. Every reconciled total and row count must equal the Gate 2 values; if one differs, set that request's resolution to `failed` with the difference, and stop the rework of anything that depends on it. Record every object steps 2-5 create, for `destroy`, as plans 25, 06, 07 and 09 do (recorded objects are skipped).
3. Metric views (when a `metric_view` request is done, or step 2 added columns they use): as plan 06 tasks 1-5 (`bundle deploy`, `bundle run register_metric_views --target dev`, `docs/registration/registration_results.md`).
4. Pages (when a `page` request is done): as plan 07 (dry run, then the live upsert in the configured domain as DRAFT with `writer=build_writer('.')` and `recorded_ids=recorded_page_ids('.')`).
5. Agents (when any request is done): as plan 09 tasks 1-5 (render with `--check`, `bundle deploy`, probe each agent, re-plan the Page links with `wtw-agentic-de link-domain --dry-run`; builds add no links or domain tags since 0.1.16).
6. Re-evaluate: rerun the benchmark over both splits as session 11 does and append a `rework round <n>` entry to `docs/tuning/accuracy_history.json`; rerun every report in `docs/evaluation/personas.md` against its existing ground truth and update `report_simulation_results.md`, keeping the round `<n>` grades beside the new ones. As in plan 13, the report run reads no tuning file and no agent instructions.
7. Compare: for each done request, the before and after (the benchmark questions and report turns it targets); then list regressions (passed in round `<n>`, fail now) and the overall score change. Write them to `results.md`.
8. Write round `<n+1>` under `reviews/gate3-acceptance/round-<n+1>/`:
   * If `decisions.needs_full_round(before_pct, after_pct, newly_failing_reports, regression_pp)` is true: write the full Gate 3 package as plan 27 does.
   * Otherwise a short confirm sheet: one `finding` per request (the change, diff link, before and after, or the reason it was deferred or failed; options `accept` / `fix`, with a `changes` entry for `fix`), one `finding` listing the regressions, a `free_text` for anything else. A deferred non-additive `pipeline` request asks the owner to reopen Gate 2.
   * The README says the scores are build checks on development data, not client results. Validate the sheet with every answer `null`.
   * Short sheet only: `wtw-agentic-de confirm-round` (or `python -m genie_ontology_modeled_knowledge_sdk.confirm_round`) must exit 0. It names each request and the finding that covers it; when two requests share a finding, split it (`--write` does, from `reviews/decisions.yaml`) and reword as needed. Do not group requests because they are the same kind: the owner answers each finding once.

## Acceptance Criteria
- [ ] Nothing deployed when no request was done.
- [ ] Pipeline totals and row counts equal the Gate 2 values, or the request is `failed` with the difference.
- [ ] Registration finished SUCCESS and every agent answered its probe after this run started.
- [ ] Before and after scores and regressions are in `results.md`.
- [ ] Round `<n+1>` validates with every answer `null`, short or full as `needs_full_round` decides.
- [ ] A short sheet has one `finding` per request (no finding covers two requests) plus one regressions finding: `wtw-agentic-de confirm-round` exits 0.

## Owned Paths
- `docs/rework/**`, `docs/registration/**`, `docs/deployment/**`, `docs/pages/**`, `docs/evaluation/**`
- `docs/tuning/accuracy_history.json`
- `reviews/gate3-acceptance/**`
- `reviews/decisions.yaml` (resolutions only)
- `docs/resources/created.json`

## Dependencies
- Session 29 (wave `r1`).
