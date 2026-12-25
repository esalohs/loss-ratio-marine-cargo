# Benchmark group B notes (session 10b, wave 6)

Checked 2026-12-25. Questions file: `docs/tuning/benchmark/group_b.yml` (51 questions, ids `b-001`..`b-035` for the policy view and `b-101`..`b-116` for the excluded records view).

## View split

The manifest (`ontology-metric-views/metric_views/manifest.json`) lists 3 views sorted by name. Group B is the second half: `mv_marine_cargo_loss_ratio_excluded_records` and `mv_marine_cargo_loss_ratio_policy`. Group A is `mv_marine_cargo_loss_ratio_claim_financials`.

Assumption: for an odd count, the middle view goes to group B (floor(3/2) = 1 view for A). If session 10a also covers `excluded_records`, the overlap is harmless: ids stay unique (`a-` vs `b-`) and coverage only gains.

## How the SQL was run

* Tokens rendered from `docs/registration/resolved_target.json`: `${target_catalog}` = `crb_we_marine_uat`, `${target_schema}` = `dev_ethan_lee_marine_cargo_published`.
* Read-only `SELECT ... MEASURE()` statements on SQL warehouse `9b2a4bf687b0b607` (Serverless Starter Warehouse) through the Statement Execution API, loaded from the workspace file with `benchmark.load_questions` (SDK 0.1.16).
* Result: 51 of 51 SUCCEEDED, 0 failed.
* `mv_marine_cargo_loss_ratio_excluded_records` has 0 rows today, so its grouped questions return no rows and its totals return 0 (or NULL for the share in b-111). Rule codes in b-114, b-115 and b-116 come from the `excluded_records` view definition (`claim_policy_matched`, `claim_loss_date_in_period`, `earned_premium_positive`).
* b-022 returns no rows by design: no underwriting year has zero or negative earned premium.

## Statement states

| id | view | type | state | rows | statement_id |
| --- | --- | --- | --- | --- | --- |
| b-001 | policy | simple | SUCCEEDED | 1 | `01f20093-08f1-1822-9f39-5e3b41545ccf` |
| b-002 | policy | simple | SUCCEEDED | 1 | `01f20093-0969-1465-9546-08eb87763f06` |
| b-003 | policy | breakdown | SUCCEEDED | 6 | `01f20093-09c0-1f74-bd2b-8101213a91e3` |
| b-004 | policy | breakdown | SUCCEEDED | 1 | `01f20093-0a15-189f-b2d4-f42d41e5bd7d` |
| b-005 | policy | breakdown | SUCCEEDED | 6 | `01f20093-0a5b-15d4-af3e-761af555f950` |
| b-006 | policy | breakdown | SUCCEEDED | 10 | `01f20093-0aa8-1e6f-a2a2-5ee52b10d4bd` |
| b-007 | policy | time | SUCCEEDED | 6 | `01f20093-0aee-1af4-bda3-6a5af65ef045` |
| b-008 | policy | time | SUCCEEDED | 44 | `01f20093-0b30-1dee-bc1c-43638d499bd9` |
| b-009 | policy | time | SUCCEEDED | 1 | `01f20093-0b72-1319-9f7b-f4a076384fc8` |
| b-010 | policy | time | SUCCEEDED | 1 | `01f20093-0bb8-1a95-ba42-12c0913be8d2` |
| b-011 | policy | filter | SUCCEEDED | 1 | `01f20093-0bff-1e7c-a233-87bd4f5c2ea1` |
| b-012 | policy | filter | SUCCEEDED | 1 | `01f20093-0c44-1b0e-8465-ee3d30ce2c62` |
| b-013 | policy | filter | SUCCEEDED | 1 | `01f20093-0c8d-123e-a495-d006a4cc0892` |
| b-014 | policy | filter | SUCCEEDED | 1 | `01f20093-0cd1-1eb9-bf99-b33e5479a37f` |
| b-015 | policy | ratio | SUCCEEDED | 6 | `01f20093-0d15-1ea2-9c62-1ddc95da6d68` |
| b-016 | policy | ratio | SUCCEEDED | 6 | `01f20093-0d6a-1af7-aa0d-d826bf93e622` |
| b-017 | policy | synonym | SUCCEEDED | 1 | `01f20093-0db9-1460-9bce-7dad2ee55fdc` |
| b-018 | policy | synonym | SUCCEEDED | 1 | `01f20093-0e0f-1bec-9609-dc6a0402c136` |
| b-019 | policy | synonym | SUCCEEDED | 6 | `01f20093-0e4d-1779-b648-546d5d304d5d` |
| b-020 | policy | synonym | SUCCEEDED | 2 | `01f20093-0e91-19d1-b63a-baf00ce78380` |
| b-021 | policy | edge | SUCCEEDED | 6 | `01f20093-0ece-1b83-9ef1-81f9293f4786` |
| b-022 | policy | edge | SUCCEEDED | 0 | `01f20093-0f16-1d48-8ec1-24125434f04a` |
| b-023 | policy | edge | SUCCEEDED | 1 | `01f20093-0f55-161d-bcd1-cd3fdc39fd32` |
| b-024 | policy | edge | SUCCEEDED | 11 | `01f20093-0fac-12cb-9820-5e0c59abd46a` |
| b-025 | policy | simple | SUCCEEDED | 1 | `01f20093-0ff0-1c02-b008-778c7e9e3aaf` |
| b-026 | policy | simple | SUCCEEDED | 1 | `01f20093-104a-19fd-a77c-2cef9ed81e69` |
| b-027 | policy | breakdown | SUCCEEDED | 6 | `01f20093-1089-16e6-8b78-dca88830d51b` |
| b-028 | policy | time | SUCCEEDED | 2 | `01f20093-10d3-1d1c-9371-b969955b9703` |
| b-029 | policy | time | SUCCEEDED | 1 | `01f20093-1118-18b0-9782-b1608eb927a4` |
| b-030 | policy | filter | SUCCEEDED | 1 | `01f20093-1160-1784-81b5-5e98273d4f36` |
| b-031 | policy | ratio | SUCCEEDED | 6 | `01f20093-11a9-1420-9c11-3b2e09857abb` |
| b-032 | policy | ratio | SUCCEEDED | 1 | `01f20093-11ec-1ca2-9597-87b62083474c` |
| b-033 | policy | synonym | SUCCEEDED | 6 | `01f20093-1232-12e8-b132-a972158021c9` |
| b-034 | policy | edge | SUCCEEDED | 1 | `01f20093-1276-1dc1-94fa-d2a02f1ca73e` |
| b-035 | policy | edge | SUCCEEDED | 5 | `01f20093-12c1-18a6-817f-91a15b8a6d9d` |
| b-101 | excluded_records | simple | SUCCEEDED | 1 | `01f20093-1305-17e0-b89a-86c9d66920b0` |
| b-102 | excluded_records | simple | SUCCEEDED | 1 | `01f20093-134a-102c-a246-818ca3efb474` |
| b-103 | excluded_records | simple | SUCCEEDED | 1 | `01f20093-1386-145f-a8d2-d228201cc2d3` |
| b-104 | excluded_records | breakdown | SUCCEEDED | 0 | `01f20093-13c8-1141-a1aa-53a354602486` |
| b-105 | excluded_records | breakdown | SUCCEEDED | 0 | `01f20093-1400-1ff2-8b2d-2c8fb8577d17` |
| b-106 | excluded_records | breakdown | SUCCEEDED | 0 | `01f20093-143b-1ca5-a5e1-768d28f5da53` |
| b-107 | excluded_records | time | SUCCEEDED | 0 | `01f20093-1475-12da-ab7b-cc9b3fc004d6` |
| b-108 | excluded_records | filter | SUCCEEDED | 1 | `01f20093-14ad-1647-ab31-b4e90e7ec54e` |
| b-109 | excluded_records | filter | SUCCEEDED | 1 | `01f20093-14ee-1aa7-9a59-11bcc94f72f7` |
| b-110 | excluded_records | filter | SUCCEEDED | 0 | `01f20093-153f-169d-a0e7-b1223adcb24e` |
| b-111 | excluded_records | ratio | SUCCEEDED | 1 | `01f20093-157a-19ce-9ac1-23d45d641b98` |
| b-112 | excluded_records | synonym | SUCCEEDED | 0 | `01f20093-15c6-1d7f-a338-142d094825ae` |
| b-113 | excluded_records | synonym | SUCCEEDED | 0 | `01f20093-1600-1b24-adc5-28bd7b922f79` |
| b-114 | excluded_records | edge | SUCCEEDED | 1 | `01f20093-1639-1c21-9921-216b773e37fa` |
| b-115 | excluded_records | edge | SUCCEEDED | 1 | `01f20093-1679-18bf-8a07-e6906417e577` |
| b-116 | excluded_records | filter | SUCCEEDED | 0 | `01f20093-16b8-1090-9cfb-48511cc1ebb1` |

## Coverage on this file alone

`benchmark.coverage(load_questions(group_b.yml), [policy.yml, excluded_records.yml])`, SDK 0.1.16:

* Per view: policy 35, excluded_records 16 (minimum 12 each: met).
* Every measure tagged at least once: policy 14 of 14, excluded_records 5 of 5.
* Every dimension tagged at least once: policy 9 of 9, excluded_records 8 of 8.
* Type mix: breakdown 8, edge 8, filter 9, ratio 5, simple 7, synonym 7, time 7.
* Problems reported (all set-level, expected for one group file):
  * 51 questions; need at least 100.
  * cross-view share 0.0% (0/51); need at least 25%.
  * question types not used: cross_view.

These three are resolved only by the combined set (group_a.yml + group_b.yml + cross_view.yml); the wave gate checks them. With 51 single-view questions here, cross_view.yml needs at least 25% of the combined total to be cross-view.
