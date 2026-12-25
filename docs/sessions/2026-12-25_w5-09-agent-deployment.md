# Session 09 (wave 5): Genie Agent Deployment & Probe

Run 704719560704888, job 748118729338354, task w5_session, mode edit (allow_deploy, allow_execute), continuation 0, 2026-12-25. Status: pass.

The UC skill `genie_build_session_runner` could not be loaded, so the bundle fallback SKILL.md was followed. Branch checked read-only via the Repos API: genie-build-development-v4 at c90fa350140a. SDK `genie_ontology_modeled_knowledge_sdk` `__version__` 0.1.16, installed from the released wheel.

## Work done

1. Render: `geniespace render agents .rendered --params ../docs/registration/resolved_target.json --check` (in-process) exit 0; target schema and 3 identifiers resolve.
2. `bundle validate --strict --target dev` (ontology-genie-agents): Validation OK. `bundle deploy --target dev`: Created genie_spaces.marine_cargo_loss_ratio_agent (owner-approved `bundle.deploy`, dev target only).
3. `bundle summary`: space id 01f20090667317c8ba2ac16cadf5937e, title `[dev ethan_lee] Marine Cargo Loss Ratio Agent`, create/update time 2026-12-25T18:24:19.604Z (after this build run started).
4. Probe with the first sample question "What is the gross incurred loss ratio by underwriting year?": message COMPLETED, query attachment, `get_message_attachment_query_result` SUCCEEDED, 6 rows. Results in `docs/deployment/deployment_results.md`.
5. Recorded for destroy with `wtw-agentic-de record-resource` (bundle ontology-genie-agents role agents, genie_space 01f20090667317c8ba2ac16cadf5937e; both target dev, created true, by agent_deployment).
6. `wtw-agentic-de link-domain --dry-run`: exit 0, 41 links planned, 0 already linked, 0 errors. `docs/pages/domain_links.md` and `docs/pages/domain_membership.md` written (dry run). No Page link and no domain tag added (published schema has no schema tags after the run).

How files were written: the SDK CLI commands (`record-resource`, `link-domain`) were run in-process (`cli.main(..., ws=WorkspaceClient())`; a subprocess fails on notebook auth) against a /tmp copy of the project; their outputs were written into the Git folder with the workspace file tools and compared byte for byte with the CLI output (created.json, domain_links.md, domain_membership.md all equal). created.json: 43 existing entries unchanged, 2 appended.

## Notes and conflicts

* Wave gate vs scope: the wave 5 gate says that with `pages_domain_id` set `domain_links.md` is a live run and `docs/pages/asset_links.json` lists the views and agents. The session scope (and the 0.1.16 rule) says builds never link: dry run only. The manifest scope was followed; `asset_links.json` was not written. The gate check 'domain_links' should accept the dry run (gate text looks stale since 0.1.16).
* The link-domain dry run plans metric view links only; it lists no agent rows, although plan 09 task 5 says it lists the agents built on the views. Reported, not changed (SDK behavior).
* 42 source URL links skipped because `sdk_config.json` has no `account_id` (owner choice).

## Checks

| Check | Result |
| --- | --- |
| render --check | pass |
| bundle validate --strict (ontology-genie-agents, dev) | pass (before deploy and after) |
| bundle validate --strict (ontology-metric-views, dev) | pass |
| bundle deploy (ontology-genie-agents, dev) | pass |
| agent_probe | pass (1/1 SUCCEEDED query attachment) |
| domain_links (link-domain --dry-run) | pass (exit 0, 0 error rows) |
| no Page link / domain tag added | pass |

## Files

* docs/deployment/deployment_results.md (new)
* docs/pages/domain_links.md (new)
* docs/pages/domain_membership.md (new)
* docs/resources/created.json (2 entries appended)

Assets: Genie space 01f20090667317c8ba2ac16cadf5937e (bundle ontology-genie-agents, dev). No Git command, no memory write.

## For later sessions

* Sessions 10a-c and tuning: agent space id 01f20090667317c8ba2ac16cadf5937e, resource key marine_cargo_loss_ratio_agent.
