# Cross-view benchmark notes (session 10c)

File: `docs/tuning/benchmark/cross_view.yml`, 45 questions (`x-001` to `x-045`), all `type:cross_view`, each tagged with two or more metric views.

## How the expected SQL was run

* Date checked: 2026-12-25 (build run 704719560704888).
* SDK `genie_ontology_modeled_knowledge_sdk` 0.1.16 (released wheel), `benchmark.load_questions` parsed the file without errors.
* Tokens `${target_catalog}.${target_schema}` rendered from `docs/registration/resolved_target.json`; each statement run read-only (SELECT only) through the Statement Execution API on the build warehouse from the same file.
* Pattern: each view is aggregated on its own with `MEASURE()` and the results are joined on shared keys (Underwriting Year, Policy ID, Policy Number, Class of Business, Maturity Status, Claim ID, Valuation Date). Premium always comes from the policy view, so it is never repeated per claim row.

## Statement states

| id | statement_id | state | rows |
|---|---|---|---|
| x-001 | 01f20092-9b4d-18cd-a760-77ff5837e3a5 | SUCCEEDED | 6 |
| x-002 | 01f20092-9c06-1a70-adc2-f4f3704b3705 | SUCCEEDED | 6 |
| x-003 | 01f20092-9cae-1f3e-b2ad-97d56964280e | SUCCEEDED | 15 |
| x-004 | 01f20092-9d49-106a-bcda-4370365f285f | SUCCEEDED | 2 |
| x-005 | 01f20092-9de9-19c4-951e-de3d2b7f6124 | SUCCEEDED | 1 |
| x-006 | 01f20092-9e88-1ee4-b4e3-0946f81ce80d | SUCCEEDED | 6 |
| x-007 | 01f20092-9f23-13f5-bdd2-89839ca364b2 | SUCCEEDED | 1 |
| x-008 | 01f20092-9fa8-1c7e-a0af-0f8819f6a045 | SUCCEEDED | 1 |
| x-009 | 01f20092-a037-1885-8961-9a9bfba84365 | SUCCEEDED | 6 |
| x-010 | 01f20092-a0aa-1dda-a8c3-bce47ac2fc4e | SUCCEEDED | 1 |
| x-011 | 01f20092-a166-1a67-9004-49a74c2b8691 | SUCCEEDED | 1 |
| x-012 | 01f20092-a20a-1b8f-8daa-422c32684714 | SUCCEEDED | 10 |
| x-013 | 01f20092-a2a5-1cde-aed3-96fbdf0fa128 | SUCCEEDED | 6 |
| x-014 | 01f20092-a336-19b4-8ecb-96f27a7074a6 | SUCCEEDED | 3 |
| x-015 | 01f20092-a3d2-136f-b8f7-eea5f3853ef8 | SUCCEEDED | 6 |
| x-016 | 01f20092-a47c-177e-b780-08a57be28fba | SUCCEEDED | 6 |
| x-017 | 01f20092-a51f-1b83-b14f-ef2ce7566489 | SUCCEEDED | 43 |
| x-018 | 01f20092-a5cc-1d7c-a7aa-44a92c8e6e09 | SUCCEEDED | 16 |
| x-019 | 01f20092-a65d-1d31-88b0-d11f6c019862 | SUCCEEDED | 3 |
| x-020 | 01f20092-a718-1337-bb7c-01e0f4eab064 | SUCCEEDED | 3 |
| x-021 | 01f20092-a797-1f19-a3f1-8b31a15ce512 | SUCCEEDED | 15 |
| x-022 | 01f20092-a82f-1bef-85d9-97ff8b8629a0 | SUCCEEDED | 10 |
| x-023 | 01f20092-a8c3-1525-b525-8f182cd24cdd | SUCCEEDED | 1 |
| x-024 | 01f20092-a95d-1ee0-9f8b-a1a34967eaa9 | SUCCEEDED | 6 |
| x-025 | 01f20092-a9e9-1575-ad1f-c09ebf871ee7 | SUCCEEDED | 6 |
| x-026 | 01f20092-aa6f-1b08-9fbd-c598a1b11af4 | SUCCEEDED | 6 |
| x-027 | 01f20092-aafe-1afd-923f-62f4ce7b52eb | SUCCEEDED | 0 |
| x-028 | 01f20092-ab52-1023-a5f3-fc0d56fe4e17 | SUCCEEDED | 0 |
| x-029 | 01f20092-abab-1b6b-a2bb-04aa4e30dd1e | SUCCEEDED | 0 |
| x-030 | 01f20092-ac06-1b77-ab89-120af78b0b7d | SUCCEEDED | 6 |
| x-031 | 01f20092-ac84-1fa2-b4f9-c3dfb7d4d625 | SUCCEEDED | 1 |
| x-032 | 01f20092-ad43-110a-8cba-fbcf39eedafe | SUCCEEDED | 44 |
| x-033 | 01f20092-adf7-17c1-a84f-e6e4b254d187 | SUCCEEDED | 2 |
| x-034 | 01f20092-ae9b-19c5-899b-f0ebb390acfc | SUCCEEDED | 6 |
| x-035 | 01f20092-af42-1c70-9a4a-6be695ebd780 | SUCCEEDED | 4 |
| x-036 | 01f20092-affd-1170-b14c-8b6bcfc22ce1 | SUCCEEDED | 6 |
| x-037 | 01f20092-b0ae-1501-a4ad-3aca7660c529 | SUCCEEDED | 6 |
| x-038 | 01f20092-b150-19f7-9b4e-a1bb788a22fd | SUCCEEDED | 3 |
| x-039 | 01f20092-b1fe-1372-8a0c-88034c5e4c3e | SUCCEEDED | 0 |
| x-040 | 01f20092-b293-191e-b4ad-0cd782be1d4d | SUCCEEDED | 6 |
| x-041 | 01f20092-b33c-1e27-a420-76ecf0e2d27a | SUCCEEDED | 1 |
| x-042 | 01f20092-b3c4-1997-bb07-f7d0f67c635f | SUCCEEDED | 5 |
| x-043 | 01f20092-b462-15f7-9386-90f0b284cdd7 | SUCCEEDED | 6 |
| x-044 | 01f20092-b4d4-1047-9b75-326a4decb9ad | SUCCEEDED | 2 |
| x-045 | 01f20092-b576-1120-95b3-42999ea33391 | SUCCEEDED | 3 |

45 of 45 SUCCEEDED. Zero-row results are expected: x-027, x-028 and x-029 read `mv_marine_cargo_loss_ratio_excluded_records`, which is empty today; x-039 lists policies where policy-book and claim-record incurred differ, and there are none.

Spot checks of results: x-001 claim counts agree in every year (223 claims; 2026 has 0); x-005 paid agrees (25,158,569.99 USD in both views, difference 0); x-010 returns 219 policies, 223 claims, 0 excluded, 0 flagged; x-031 returns one shared valuation date.

## Coverage (`benchmark.coverage`)

Own file only, against `ontology-metric-views/metric_views`:

* 45 questions, 45 cross-view (share 1.0). Per view: policy 44, claim_financials 40, excluded_records 8.
* Every measure and every dimension of all three metric views is tagged at least once in this file (no zero counts).
* Problems reported for the file alone, expected because they are set-level targets: `45 questions; need at least 100`, `excluded_records: 8 questions; need at least 12`, `question types not used: simple, breakdown, time, filter, ratio, synonym, edge` (10a / 10b supply these).

Combined, informational at the time of writing: `group_a.yml` (51 questions) + this file = 96 questions, cross-view share 0.469, per view policy 44, claim_financials 75, excluded_records 24; only problem `96 questions; need at least 100`. `group_b.yml` was not yet a question list (10b still running). The 45 cross-view questions keep the share at 25% or more as long as the combined set has at most 180 questions.
