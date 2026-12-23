# Cross-view benchmark notes (session 10c, wave 6)

Checked 2026-12-23, build run 805753520535037. File: `docs/tuning/benchmark/cross_view.yml` (50 questions, `x-001` to `x-050`).

## How expected_sql was run

* The tokens `${target_catalog}.${target_schema}` were rendered to the dev resolved target `crb_we_marine_uat.dev_ethan_lee_published_v2`.
* Each statement was read back from the saved file and run read-only (SELECT only) through the Statement Execution API on warehouse `9b2a4bf687b0b607`.
* The file was parsed with `benchmark.load_questions` (SDK 0.1.14): 50 questions, 50 unique ids. Every question text, expected_sql and tag list matches the set that was authored and pre-run.

## Statement states

| id | state | statement_id | rows |
| --- | --- | --- | --- |
| x-001 | SUCCEEDED | 01f1fe8f-42eb-17a1-9c02-9e5eecef9288 | 6 |
| x-002 | SUCCEEDED | 01f1fe8f-42fc-1984-9c33-0953565e0359 | 6 |
| x-003 | SUCCEEDED | 01f1fe8f-430a-1146-ad8e-147d60604c36 | 220 |
| x-004 | SUCCEEDED | 01f1fe8f-4306-18fd-a4bd-8eca24ba7c38 | 3 |
| x-005 | SUCCEEDED | 01f1fe8f-4301-1a1e-aa4e-44559b3b32f5 | 6 |
| x-006 | SUCCEEDED | 01f1fe8f-4305-140a-afed-c65d387401b6 | 3 |
| x-007 | SUCCEEDED | 01f1fe8f-438c-1b6e-9529-9851a0e75f2a | 15 |
| x-008 | SUCCEEDED | 01f1fe8f-4391-1d8f-8754-c043aa9cf84f | 3 |
| x-009 | SUCCEEDED | 01f1fe8f-4399-188e-ac3e-c69090e3c11d | 5 |
| x-010 | SUCCEEDED | 01f1fe8f-4399-11d8-91e5-9e074b2ab717 | 1 |
| x-011 | SUCCEEDED | 01f1fe8f-439e-11c7-8206-216bf097c7b7 | 209 |
| x-012 | SUCCEEDED | 01f1fe8f-43a2-155a-a8ff-822a3e9ce856 | 1 |
| x-013 | SUCCEEDED | 01f1fe8f-43e4-1756-8ba6-7602a686decb | 6 |
| x-014 | SUCCEEDED | 01f1fe8f-43fc-15e7-b1d0-9d297404786d | 6 |
| x-015 | SUCCEEDED | 01f1fe8f-43fb-1460-b3cf-3713e69ec42b | 6 |
| x-016 | SUCCEEDED | 01f1fe8f-43ff-16e9-ac41-b18dab0e7b51 | 6 |
| x-017 | SUCCEEDED | 01f1fe8f-4408-1cb3-9899-a55604790221 | 38 |
| x-018 | SUCCEEDED | 01f1fe8f-4410-1912-b44c-1a3d6309e76e | 1 |
| x-019 | SUCCEEDED | 01f1fe8f-4448-1bb1-95d4-b714f397754e | 6 |
| x-020 | SUCCEEDED | 01f1fe8f-4459-1440-a843-7c7d405ffac4 | 1 |
| x-021 | SUCCEEDED | 01f1fe8f-445a-1de3-a3ef-4298848660c4 | 5 |
| x-022 | SUCCEEDED | 01f1fe8f-4460-1148-8238-f9f637453bea | 3 |
| x-023 | SUCCEEDED | 01f1fe8f-4466-1ea8-894b-b71d3110fd3f | 6 |
| x-024 | SUCCEEDED | 01f1fe8f-4468-18bf-b392-5504f2381410 | 6 |
| x-025 | SUCCEEDED | 01f1fe8f-44bb-1c25-86eb-f8d760f411e7 | 1 |
| x-026 | SUCCEEDED | 01f1fe8f-44be-1358-b859-4f5ea98f2518 | 3 |
| x-027 | SUCCEEDED | 01f1fe8f-44c0-1b5c-9156-cb426f97ac87 | 1 |
| x-028 | SUCCEEDED | 01f1fe8f-44cd-1cb8-945d-75cb170d96dc | 3 |
| x-029 | SUCCEEDED | 01f1fe8f-44d9-1273-aaa0-05bee818a0e0 | 2 |
| x-030 | SUCCEEDED | 01f1fe8f-44d8-16be-ad7a-f05efb9d1c62 | 3 |
| x-031 | SUCCEEDED | 01f1fe8f-4517-1142-953e-eab53110810d | 6 |
| x-032 | SUCCEEDED | 01f1fe8f-451a-1959-b6e2-8a37566042c3 | 6 |
| x-033 | SUCCEEDED | 01f1fe8f-452c-1975-a857-88362277b8bc | 6 |
| x-034 | SUCCEEDED | 01f1fe8f-4535-1da5-9ab7-07e8996157f5 | 3 |
| x-035 | SUCCEEDED | 01f1fe8f-4534-1c82-83e8-3960b18015fb | 0 |
| x-036 | SUCCEEDED | 01f1fe8f-453d-143b-9673-2fdbef4db8bc | 3 |
| x-037 | SUCCEEDED | 01f1fe8f-4570-184b-a62f-d9c239db588d | 110 |
| x-038 | SUCCEEDED | 01f1fe8f-456f-1ab3-8f46-2d98895e550d | 5 |
| x-039 | SUCCEEDED | 01f1fe8f-4589-1d6a-a5f1-fb69c42b677e | 6 |
| x-040 | SUCCEEDED | 01f1fe8f-4588-16ad-8d9c-660d49eb7c13 | 1 |
| x-041 | SUCCEEDED | 01f1fe8f-459a-1fcb-bb15-b50afa1cc63b | 41 |
| x-042 | SUCCEEDED | 01f1fe8f-4591-1595-a0b7-8f523a34fe0e | 44 |
| x-043 | SUCCEEDED | 01f1fe8f-45c9-1d7d-936e-82286b0df5e7 | 6 |
| x-044 | SUCCEEDED | 01f1fe8f-45ca-11c6-9671-cdb7a47c2c1c | 6 |
| x-045 | SUCCEEDED | 01f1fe8f-45e4-160f-9ae4-31c832a8729c | 1 |
| x-046 | SUCCEEDED | 01f1fe8f-45e4-1c0d-ad10-2795888dc68b | 1 |
| x-047 | SUCCEEDED | 01f1fe8f-45f1-1e8c-98ef-e7498f3d3d6f | 1 |
| x-048 | SUCCEEDED | 01f1fe8f-45f3-1614-9f0f-e68aca9b490b | 2 |
| x-049 | SUCCEEDED | 01f1fe8f-4622-1288-a971-081a40a15604 | 6 |
| x-050 | SUCCEEDED | 01f1fe8f-4630-12e2-8ab7-dccc832a1d45 | 6 |

Result: 50 of 50 SUCCEEDED. `x-035` returns 0 rows on purpose: it lists reconciliation breaks over 1 unit of currency, and there are none (tagged `edge:may_be_empty`; `x-003` shows the same check with every row).

## Coverage on this file alone

Ran `benchmark.coverage` on `cross_view.yml` against the three metric views in `ontology-metric-views/metric_views/marine_cargo_loss_ratio/`.

* Questions per view: claims 46, client_statement 14, policy_loss_ratio 42. Each view is above the minimum of 12.
* Cross-view share: 50 of 50 (1.0). The gate minimum is 0.25.
* Every measure and every dimension of all three views is tagged at least once in this file.
* Problems reported, both expected for a cross-view-only file:
  * "50 questions; need at least 100". The 100 to 498 total is checked on the combined 10a + 10b + 10c set.
  * "question types not used: simple, breakdown, time, filter, ratio, synonym, edge". All 10c questions are `type:cross_view`, so the other types must come from 10a and 10b. Free labels such as `synonym:*`, `edge:*` and `kpi:*` are used here, but they do not count as types.

## Notes for tuning

* Joins happen between per-view CTEs on shared dimensions (Underwriting Year, Client ID, Client Name, Policy Number, Original Currency, Valuation Date, FX Rate Type, Is Broker Office, Policy Inception Date). Metric views are never joined to each other directly.
* Reconciliation questions (x-003, x-006, x-007, x-035, x-039, x-044, x-049, x-050) show the views agree in this data. They are useful regression checks after metric view tuning.
* x-028 uses `MAX(`FX Rate Date`)` with an explicit GROUP BY on the claims metric view, which the warehouse accepted.
* The ids use the prefix `x-`, which does not collide with 10a or 10b ids.
