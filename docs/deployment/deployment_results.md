# Genie Agent deployment results

Build run 704719560704888 (job 748118729338354, wave 5, session 09), 2026-12-25. Bundle `ontology-genie-agents`, target `dev`, branch genie-build-development-v4 at commit c90fa350140a.

* Render: `geniespace render agents .rendered --params ../docs/registration/resolved_target.json --check` exit 0 (target schema and 3 identifiers resolve), 2026-12-25T18:23:58Z.
* `bundle validate --strict --target dev`: Validation OK.
* `bundle deploy --target dev`: Created genie_spaces.marine_cargo_loss_ratio_agent (1 created, 0 changed, 0 deleted).

| Resource key | Space id | Deploy time (space create_time / update_time) | Probe question | Attachment type | Query state | Error |
| --- | --- | --- | --- | --- | --- | --- |
| marine_cargo_loss_ratio_agent | 01f20090667317c8ba2ac16cadf5937e | 2026-12-25T18:24:19.604Z | What is the gross incurred loss ratio by underwriting year? | query | SUCCEEDED | |

Probe details (agent_probe):

* Asked at 2026-12-25T18:24:40Z with `w.genie.start_conversation_and_wait`; message status COMPLETED (conversation 01f20090732c106595229b3b1eba89d9, message 01f20090734d115ea8eb9a08acf74e06).
* Query attachment 01f2009075901e25bd9b4245724b6500: `get_message_attachment_query_result` state SUCCEEDED, 6 rows. Genie queried `mv_marine_cargo_loss_ratio_policy` with the measure Gross Incurred Loss Ratio grouped by Underwriting Year.
* Text answer: 2021 46.34%, 2022 3.50%, 2023 4.70%, 2024 6.53%, 2025 3.78%, 2026 0.00% (2026 has no incurred losses yet, as session 08 noted).

Deployed space: title `[dev ethan_lee] Marine Cargo Loss Ratio Agent`, warehouse 9b2a4bf687b0b607, parent path `/Workspace/Users/ethan.lee@databricks.com/.bundle/loss_ratio_marine_cargo-ontology-genie-agents/dev/genie`, 3 data sources (`mv_marine_cargo_loss_ratio_claim_financials`, `mv_marine_cargo_loss_ratio_excluded_records`, `mv_marine_cargo_loss_ratio_policy`).

Recorded for destroy in `docs/resources/created.json` (by `agent_deployment`): bundle `ontology-genie-agents` (role agents, target dev) and genie_space `01f20090667317c8ba2ac16cadf5937e` (target dev), both created true.
