# 00 Source Inventory

## Status: no supplemental inputs provided

No supplemental files or dashboard exports were supplied for `marine_cargo_loss_ratio`, so no context documents or glossary candidates were extracted.

## Config values checked

| Source | Field | Value |
|---|---|---|
| `sdk_config.json` | `supplemental_volume_dirs` | not set |
| `sdk_config.json` | `dashboard_inputs` | not set |
| `project.yaml` | `sources.context` | not set (commented out) |
| `project.yaml` | `sources.dashboards` | not set (commented out) |
| `docs/inputs_report.md` | `## Supplemental inputs` | "No `supplemental_volume_dirs` or `dashboard_inputs` configured in `sdk_config.json`." |

| path | type | size_bytes | status | context_doc |
|---|---|---|---|---|
| none | — | — | — | — |

Unreadable paths: none (no paths listed).

Glossary conflicts with the owner glossary: none (no supplemental files; `docs/glossary/` not compared).

To add supplemental context later, list volume folders under `project.yaml` `sources.context` / `sources.dashboards`, regenerate the config and rerun session 03.

## Date

2026-12-25
