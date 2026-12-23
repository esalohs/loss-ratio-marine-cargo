# Session 09 (wave 5): Genie Agent Deployment & Probe

Build run 805753520535037, job 785333219492821, task w5_session, branch `genie-build-development` (head 134fdb0, checked read-only via the Repos API), continuation 0. Mode edit, allow_execute and allow_deploy. SDK wheel 0.1.14 installed from the releases volume; `__version__` = `0.1.14`. No Git commands, no agent file edits.

## Work

1. Render: `geniespace render agents .rendered --params ../docs/registration/resolved_target.json --check` (in-process via `geniespace.main`, from `ontology-genie-agents/`): exit 0, target schema and 3 identifiers resolve. `.rendered/` is gitignored and not counted as a changed file.
2. `bundle validate --strict --target dev` in `ontology-genie-agents/`: Validation OK. Deploy (owner-approved `bundle.deploy`, dev): `Created genie_spaces.marine_cargo_loss_ratio_agent`.
3. `bundle summary`: space id `01f1fe8c7eff112eaa2e7537beb90e49`, title `[dev ethan_lee] Marine Cargo Loss Ratio Agent`, create_time 2026-12-23T04:51:20Z (build run started 03:57:06Z).
4. Probe with the first sample question of the deployed space (GA split loss ratio by underwriting year): COMPLETED, query attachment, `get_message_attachment_query_result` SUCCEEDED, 6 rows; figures consistent with sessions 05 and 08.
5. Results written to `docs/deployment/deployment_results.md`.

## Decisions and conflicts

* Plan 09 task 5 (`wtw-agentic-de link-domain`) writes `docs/pages/asset_links.json`, `docs/pages/domain_links.md` and `docs/pages/domain_membership.md`. The plan lists them as owned paths, but the manifest session gives only `docs/deployment/**`, and the manifest scope names render, deploy, probe and record only. Manifest wins (guardrail 3): task 5 was not run, not even the dry run (it writes `docs/pages/domain_links.md`). Recorded as a request to the owner.
* "First sample question" was taken from the deployed `config.sample_questions` order (sorted by id), which differs from the order in session 08's summary.

## Checks

| Check | Result |
|---|---|
| render --check | pass |
| bundle validate --strict (ontology-genie-agents, dev) | pass |
| bundle deploy (ontology-genie-agents, dev) | pass |
| deployed after run start | pass (04:51:20Z > 03:57:06Z) |
| agent_probe | pass (1 of 1 SUCCEEDED query attachment) |
| bundle validate --strict (ontology-metric-views, dev) | pass |
| link-domain | skipped (outside manifest owned_paths and scope) |

## Requests

* owner: allow session 09 to write `docs/pages/asset_links.json`, `docs/pages/domain_links.md`, `docs/pages/domain_membership.md` (add to the manifest owned_paths and scope) or run `wtw-agentic-de link-domain --dry-run` then `link-domain` manually.

## Files and assets

* Files: `docs/deployment/deployment_results.md`.
* Assets: Genie space `marine_cargo_loss_ratio_agent` (01f1fe8c7eff112eaa2e7537beb90e49) via bundle `ontology-genie-agents` (dev).
* Owner note (from session 08): Client Name is exposed in all three views; decide on masking before sharing the agent.
