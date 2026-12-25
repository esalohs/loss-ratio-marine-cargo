# Session 09: Genie Agent Deployment & Probe

## Scope
Render and deploy the `ontology-genie-agents` bundle to the `dev` target, ask each deployed agent one sample question, and record the space ids and results in `docs/deployment/`. This is the only session in its wave, because it deploys.

## Context
* Skill: none required. `ontology-genie-agents/README.md` documents the render step, the overrides file and deploy (`genie_spaces` resource, `engine: direct`).
* Workspace values come from the gitignored `ontology-genie-agents/.databricks/bundle/dev/variable-overrides.json`, written by the owner. Never print, edit or commit it. If it is missing, stop with `status: "blocked"`.
* Approvals: `bundle.deploy` of `ontology-genie-agents` (`dev`) is in the session's `authorizations`. Asking a question through the Genie conversation API is a read of the deployed agent.
* Do not edit agent files here. A defect in an agent file is session 08's: record a `request` and stop with `status: "fail"`.

## Tasks
1. Render the agents with `python -m genie_ontology_modeled_knowledge_sdk.geniespace render <src> <dst> --params docs/registration/resolved_target.json --check` (resolved catalog and schema from session 06). From `ontology-genie-agents/`, run `bundle validate --strict --target dev`, then `bundle deploy --target dev`.
2. Read each deployed space id from `bundle summary`.
3. For each agent, run `w.genie.start_conversation_and_wait(space_id, <first sample question>)`. Check that it returns a query attachment and that `get_message_attachment_query_result` is `SUCCEEDED`.
4. Write `docs/deployment/deployment_results.md` with one row per agent: resource key, space id, deploy time, probe question, attachment type, query state, error. Record the deploy for `destroy`: `wtw-agentic-de record-resource --kind bundle --id ontology-genie-agents --role agents --target dev --created true --by agent_deployment`, and `--kind genie_space --id <space id> --target dev --created true --by agent_deployment` per agent (writes `docs/resources/created.json`; a recorded object keeps its first answer).
5. Plan the Page links: run `wtw-agentic-de link-domain --dry-run` and check `docs/pages/domain_links.md`. It lists, for each page in `docs/pages/pages_results.md`, the metric views that mention the term or a synonym, the agents built on them and (when `sdk_config.json` has `account_id`) the term's source URLs. Since 0.1.16 a build adds no Page links and no domain tags: only `wtw-agentic-de promote` does, on the prod assets (`docs/design/promote.md` sections 4-5). Do not run `link-domain` without `--dry-run` (it would only run as a dry run with a note). A plan error (exit 1) is a `fail`.

## Acceptance Criteria
- [ ] Every agent is deployed after this build run started, and its space id is recorded (also under `resolved_targets` in the status file).
- [ ] Every probe returned a `SUCCEEDED` query attachment. A text-only answer is a failure: record it for session 10.
- [ ] `link-domain --dry-run` exited 0 and `docs/pages/domain_links.md` has no error row.
- [ ] No Page link and no domain tag was added by this session.

## Owned Paths
- `docs/deployment/**`
- `docs/pages/asset_links.json`
- `docs/pages/domain_links.md`
- `docs/pages/domain_membership.md`
- `docs/resources/created.json`

## Dependencies
- Session 08: agent files and resource entries.
