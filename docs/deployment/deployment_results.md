# Genie Agent deployment results

Session 09 (wave 5), build run 805753520535037 (started 2026-12-23T03:57:06Z), branch `genie-build-development` at 134fdb0. Bundle `ontology-genie-agents`, target `dev`, engine direct. SDK 0.1.14.

## Steps

| Step | Result |
|---|---|
| `geniespace render agents .rendered --params ../docs/registration/resolved_target.json --check` | exit 0: target schema and 3 identifiers resolve; rendered `.rendered/marine_cargo_loss_ratio_agent.geniespace.json` |
| `bundle validate --strict --target dev` | Validation OK |
| `bundle deploy --target dev` | `Created genie_spaces.marine_cargo_loss_ratio_agent` (1 created, 0 changed, 0 deleted) |
| `bundle summary --target dev` | space id read from `resources.genie_spaces.marine_cargo_loss_ratio_agent.id` |

## Agents

| Resource key | Space id | Title | Deploy time (create_time, UTC) | Probe question | Attachment type | Query state | Rows | Error |
|---|---|---|---|---|---|---|---|---|
| marine_cargo_loss_ratio_agent | 01f1fe8c7eff112eaa2e7537beb90e49 | [dev ethan_lee] Marine Cargo Loss Ratio Agent | 2026-12-23T04:51:20Z | What is the gross loss ratio excluding general average compared with the general average loss ratio by underwriting year? | query | SUCCEEDED | 6 | none |

The probe question is the first entry of `config.sample_questions` in the deployed space (the serialized space sorts sample questions by id). The space was created after the build run started (04:51:20Z > 03:57:06Z).

## Probe detail

* Conversation 01f1fe8c8c4c16dd93f04e17d86f9f50, message 01f1fe8c8c751b64a41f0dec56c0112c, status COMPLETED in about 26 s.
* Generated SQL used `MEASURE(Gross Loss Ratio excl General Average)` and `MEASURE(General Average Loss Ratio)` from `mv_marine_cargo_loss_ratio_policy_loss_ratio`, grouped by `Underwriting Year`.
* Result (gross excl GA / GA loss ratio): 2021 0.4634 / 0; 2022 0.0350 / 0; 2023 0.0430 / 0.0040; 2024 0.0653 / 0; 2025 0.0378 / 0; 2026 0 / 0. The 2023 sum (0.0470) and the other years match the gross loss ratios recorded by sessions 05 and 08.

## Check: agent_probe

pass: 1 of 1 agents answered their first sample question with a SUCCEEDED query attachment.
