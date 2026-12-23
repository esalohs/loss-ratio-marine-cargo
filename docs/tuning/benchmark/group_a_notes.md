# Benchmark group A notes (session 10a, wave 6)

Date checked: 2026-12-23. Build run 805753520535037. File: `docs/tuning/benchmark/group_a.yml` (73 questions, ids a-001 to a-073).

## Scope

* Group A is the first half of `ontology-metric-views/metric_views/manifest.json` sorted by name, rounded up to 2 of 3 views: `mv_marine_cargo_loss_ratio_claims` (51 questions) and `mv_marine_cargo_loss_ratio_client_statement` (22 questions). This is an assumption because plan 10 does not say how to split an odd view count. `mv_marine_cargo_loss_ratio_policy_loss_ratio` is left for group B (10b).
* All questions here are single-view. Cross-view questions belong to 10c (`x-` ids).
* expected_sql uses `${target_catalog}.${target_schema}`. The statement runs used crb_we_marine_uat.dev_ethan_lee_published_v2 (docs/registration/resolved_target.json) on warehouse 9b2a4bf687b0b607. The statements were read-only SELECTs against the registered metric views using MEASURE().
* I did not read the agent instructions or the sample_questions. Wording was written from the metric view YAML and the profiled data values, and it avoids measure display names wherever practical.

## Coverage (benchmark.coverage, SDK 0.1.14, on this file and the two group A view YAMLs)

* Total 73. Per view: claims 51, client_statement 22. Both are at least 12.
* Type mix: breakdown 16, filter 13, time 11, synonym 10, simple 9, edge 8, ratio 6. Each question has exactly one type tag.
* Measures with zero questions: none (all 17 claims measures and all 4 client_statement measures are tagged). Dimensions with zero questions: none (all 14 claims dimensions and all 4 client_statement dimensions are tagged).
* Problems that apply only at the combined-set level and are expected for a single file: fewer than 100 questions (73), cross-view share 0% (needs at least 25%), type cross_view unused. These are covered at the wave gate by group_b and cross_view.
* Default split (assign_splits): 53 tuning, 20 holdout.

## Data notes affecting expected answers

* Recoveries are 0 in this data, so net incurred equals gross incurred (a-005, a-047).
* `Is Broker Office` is false for every claim row (a-018, a-049). There is a single valuation date (2026-12-20) and FX rate date (2026-11-30), and the FX rate type is ECLIPSE.
* Underwriting years run 2021 to 2025. Year 2020 returns NULL (a-046, a-072).
* The statement claim count counts a claim once per currency, so its total (224) is higher than the claims view count (223) (a-052, a-071).

## Statement states

| id | split | state | statement_id |
| --- | --- | --- | --- |
| a-001 | tuning | SUCCEEDED | 01f1fe8e-4a74-1d8e-8875-3e2dd28c82e7 |
| a-002 | tuning | SUCCEEDED | 01f1fe8e-4aeb-1886-94ba-186e7aae6003 |
| a-003 | holdout | SUCCEEDED | 01f1fe8e-4b65-17d0-95ad-071637e380ae |
| a-004 | holdout | SUCCEEDED | 01f1fe8e-4be2-1f42-b1b4-b7e565072908 |
| a-005 | holdout | SUCCEEDED | 01f1fe8e-4c61-11b5-a3ba-d1a99663139f |
| a-006 | tuning | SUCCEEDED | 01f1fe8e-4ce0-1cb0-b4b4-b3a39d9ec486 |
| a-007 | tuning | SUCCEEDED | 01f1fe8e-4d4f-1058-9f83-0005fe3bec16 |
| a-008 | tuning | SUCCEEDED | 01f1fe8e-4dbf-17f8-a3e6-04c4aff41498 |
| a-009 | holdout | SUCCEEDED | 01f1fe8e-4e22-1872-a9d6-da5edff8fb1e |
| a-010 | tuning | SUCCEEDED | 01f1fe8e-4ea2-129c-aff5-349f82ed8d1f |
| a-011 | holdout | SUCCEEDED | 01f1fe8e-4f26-10b2-ab26-af9f1eea4a7a |
| a-012 | holdout | SUCCEEDED | 01f1fe8e-4fa9-1e2b-b2bb-6c4043aa84d4 |
| a-013 | tuning | SUCCEEDED | 01f1fe8e-5019-1d77-b515-bfa13b3640c3 |
| a-014 | holdout | SUCCEEDED | 01f1fe8e-5097-13f6-aea2-edfbc349bc35 |
| a-015 | holdout | SUCCEEDED | 01f1fe8e-512d-19e1-b508-726bfe193a73 |
| a-016 | holdout | SUCCEEDED | 01f1fe8e-51bc-16f4-a904-c5aae3b8109f |
| a-017 | tuning | SUCCEEDED | 01f1fe8e-523c-1e87-a80a-c8b2e24f1f85 |
| a-018 | tuning | SUCCEEDED | 01f1fe8e-52b3-17ba-b7c6-0c705f56ef93 |
| a-019 | holdout | SUCCEEDED | 01f1fe8e-5343-15cb-834d-7f45d3694d69 |
| a-020 | tuning | SUCCEEDED | 01f1fe8e-53ae-13b5-9bcb-f5795b86cbab |
| a-021 | holdout | SUCCEEDED | 01f1fe8e-5451-1b86-b561-1fac58d8049d |
| a-022 | tuning | SUCCEEDED | 01f1fe8e-54ee-176b-abf5-7bd402862017 |
| a-023 | tuning | SUCCEEDED | 01f1fe8e-5570-14d8-a053-911af7893b6b |
| a-024 | tuning | SUCCEEDED | 01f1fe8e-55f1-17d4-a9dd-62c4154f1fb5 |
| a-025 | tuning | SUCCEEDED | 01f1fe8e-5675-132a-b742-138261958dff |
| a-026 | holdout | SUCCEEDED | 01f1fe8e-56f0-10b7-acf6-5e4f8356d724 |
| a-027 | holdout | SUCCEEDED | 01f1fe8e-5776-1d1e-8b64-e4af488e66ea |
| a-028 | tuning | SUCCEEDED | 01f1fe8e-57f5-11c9-950b-71aa6eb149c2 |
| a-029 | holdout | SUCCEEDED | 01f1fe8e-5877-1bc7-9347-b217f072cd2d |
| a-030 | tuning | SUCCEEDED | 01f1fe8e-58ed-180d-a46d-4203d566462e |
| a-031 | tuning | SUCCEEDED | 01f1fe8e-5992-1d57-be29-8f66e56bdd0a |
| a-032 | tuning | SUCCEEDED | 01f1fe8e-5a23-1ff5-a541-b9fbb4ded449 |
| a-033 | holdout | SUCCEEDED | 01f1fe8e-5aaa-1993-ad5e-723e8c8670c7 |
| a-034 | tuning | SUCCEEDED | 01f1fe8e-5b27-1e49-b996-b925cacb40a7 |
| a-035 | tuning | SUCCEEDED | 01f1fe8e-5bad-17ba-953d-ad98dde612c9 |
| a-036 | tuning | SUCCEEDED | 01f1fe8e-5c3b-1af5-98aa-e70d73eb5209 |
| a-037 | tuning | SUCCEEDED | 01f1fe8e-5cba-1bde-9fb0-68284344ed03 |
| a-038 | tuning | SUCCEEDED | 01f1fe8e-5d2e-19b3-ad1d-c08bea0f5411 |
| a-039 | tuning | SUCCEEDED | 01f1fe8e-5da6-15d7-b69b-0a8d6ee7467e |
| a-040 | tuning | SUCCEEDED | 01f1fe8e-5e19-19a7-83f6-45b9070ef0f3 |
| a-041 | tuning | SUCCEEDED | 01f1fe8e-5e9a-1b3b-a398-3889b8e037ac |
| a-042 | tuning | SUCCEEDED | 01f1fe8e-5f35-1219-b7bd-0512bd843370 |
| a-043 | tuning | SUCCEEDED | 01f1fe8e-5fb7-15d7-b71b-024992399612 |
| a-044 | tuning | SUCCEEDED | 01f1fe8e-6026-195c-93eb-f08f9485196b |
| a-045 | tuning | SUCCEEDED | 01f1fe8e-60a0-17e2-9c4e-7c04e7cd5342 |
| a-046 | tuning | SUCCEEDED | 01f1fe8e-6123-1858-8b8a-7900c8c825e6 |
| a-047 | holdout | SUCCEEDED | 01f1fe8e-61a8-1ec5-b4bc-369dad9ed7af |
| a-048 | tuning | SUCCEEDED | 01f1fe8e-6215-1838-87c2-554b52bfde57 |
| a-049 | tuning | SUCCEEDED | 01f1fe8e-6298-1de7-9fee-15e5fa02d58c |
| a-050 | tuning | SUCCEEDED | 01f1fe8e-6341-106c-ab1a-c6fd75b978ec |
| a-051 | tuning | SUCCEEDED | 01f1fe8e-63bf-1704-8acf-11cbf1de70cd |
| a-052 | tuning | SUCCEEDED | 01f1fe8e-645b-145e-a080-808c40b29c01 |
| a-053 | holdout | SUCCEEDED | 01f1fe8e-64cc-183c-b822-466f359ce23c |
| a-054 | holdout | SUCCEEDED | 01f1fe8e-653f-1ebe-8613-e4eecb964ab5 |
| a-055 | tuning | SUCCEEDED | 01f1fe8e-6596-1bc7-82aa-868bcb868312 |
| a-056 | holdout | SUCCEEDED | 01f1fe8e-6608-1f15-8553-e80756921359 |
| a-057 | tuning | SUCCEEDED | 01f1fe8e-666f-19cf-a7be-5a34f3fc7994 |
| a-058 | holdout | SUCCEEDED | 01f1fe8e-6726-197d-b452-5601c4caba69 |
| a-059 | tuning | SUCCEEDED | 01f1fe8e-67c3-17c0-a915-e8151e739193 |
| a-060 | tuning | SUCCEEDED | 01f1fe8e-6859-1e26-b1bf-0f70354f3ace |
| a-061 | tuning | SUCCEEDED | 01f1fe8e-68e2-1b3e-a570-7e16a7e0cbbf |
| a-062 | tuning | SUCCEEDED | 01f1fe8e-695f-1133-a73f-bd3d384b1b92 |
| a-063 | tuning | SUCCEEDED | 01f1fe8e-69d7-17e6-8912-91e0f178273b |
| a-064 | tuning | SUCCEEDED | 01f1fe8e-6a59-123e-9fa8-3a75e50dd118 |
| a-065 | tuning | SUCCEEDED | 01f1fe8e-6ae6-12e3-b5c9-379e6d017e9b |
| a-066 | tuning | SUCCEEDED | 01f1fe8e-6b77-1986-ad24-a5906d4f6a3b |
| a-067 | tuning | SUCCEEDED | 01f1fe8e-6bed-1365-8204-32d696c8ac3c |
| a-068 | tuning | SUCCEEDED | 01f1fe8e-6c79-14d8-afde-87ae541536e6 |
| a-069 | tuning | SUCCEEDED | 01f1fe8e-6ced-1ea4-8637-4484698bdd04 |
| a-070 | tuning | SUCCEEDED | 01f1fe8e-6d7d-1be6-a8a6-1a95baaa3aab |
| a-071 | tuning | SUCCEEDED | 01f1fe8e-6dc6-1aaf-b9f2-60a48302879d |
| a-072 | tuning | SUCCEEDED | 01f1fe8e-6e44-11a7-b160-1d99ea3851de |
| a-073 | tuning | SUCCEEDED | 01f1fe8e-6ea8-1f28-b956-7778dea07915 |
