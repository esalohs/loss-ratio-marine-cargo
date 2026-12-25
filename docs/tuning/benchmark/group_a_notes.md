# Benchmark group A notes (session 10a, wave 6, run 704719560704888)

Date: 2026-12-25. SDK `genie_ontology_modeled_knowledge_sdk` 0.1.16 (released wheel).

## View group

`ontology-metric-views/metric_views/manifest.json` has 3 views. Sorted by name: `mv_marine_cargo_loss_ratio_claim_financials`, `mv_marine_cargo_loss_ratio_excluded_records`, `mv_marine_cargo_loss_ratio_policy`. Group A = first ceil(3/2) = 2 views: `claim_financials` and `excluded_records`. Assumption: with an odd count the middle view goes to group A; if 10b also covers `excluded_records` the overlap is harmless (ids differ, coverage only counts more).

## Questions

51 questions in `group_a.yml` (ids `a-001` to `a-051`): 35 on `claim_financials`, 16 on `excluded_records`. Types: simple 10, breakdown 9, filter 10, time 5, ratio 5, synonym 6, edge 6 (cross_view is session 10c). Every measure and dimension of both views is tagged at least once. Sample questions of the agent were avoided.

`excluded_records` has 0 rows today, so its questions return 0, NULL (ratio over zero denominator) or no rows; the SQL still runs and stays valid when exceptions appear.

## expected_sql runs

Each `expected_sql` was rendered with the resolved dev target (`docs/registration/resolved_target.json`) and run read-only via the Statement Execution API on the target's warehouse, from the committed file. Every id below reached state SUCCEEDED.

| id | state |
| --- | --- |
| a-001 | SUCCEEDED |
| a-002 | SUCCEEDED |
| a-003 | SUCCEEDED |
| a-004 | SUCCEEDED |
| a-005 | SUCCEEDED |
| a-006 | SUCCEEDED |
| a-007 | SUCCEEDED |
| a-008 | SUCCEEDED |
| a-009 | SUCCEEDED |
| a-010 | SUCCEEDED |
| a-011 | SUCCEEDED |
| a-012 | SUCCEEDED |
| a-013 | SUCCEEDED |
| a-014 | SUCCEEDED |
| a-015 | SUCCEEDED |
| a-016 | SUCCEEDED |
| a-017 | SUCCEEDED |
| a-018 | SUCCEEDED |
| a-019 | SUCCEEDED |
| a-020 | SUCCEEDED |
| a-021 | SUCCEEDED |
| a-022 | SUCCEEDED |
| a-023 | SUCCEEDED |
| a-024 | SUCCEEDED |
| a-025 | SUCCEEDED |
| a-026 | SUCCEEDED |
| a-027 | SUCCEEDED |
| a-028 | SUCCEEDED |
| a-029 | SUCCEEDED |
| a-030 | SUCCEEDED |
| a-031 | SUCCEEDED |
| a-032 | SUCCEEDED |
| a-033 | SUCCEEDED |
| a-034 | SUCCEEDED |
| a-035 | SUCCEEDED |
| a-036 | SUCCEEDED |
| a-037 | SUCCEEDED |
| a-038 | SUCCEEDED |
| a-039 | SUCCEEDED |
| a-040 | SUCCEEDED |
| a-041 | SUCCEEDED |
| a-042 | SUCCEEDED |
| a-043 | SUCCEEDED |
| a-044 | SUCCEEDED |
| a-045 | SUCCEEDED |
| a-046 | SUCCEEDED |
| a-047 | SUCCEEDED |
| a-048 | SUCCEEDED |
| a-049 | SUCCEEDED |
| a-050 | SUCCEEDED |
| a-051 | SUCCEEDED |

## Coverage (own file)

`benchmark.coverage(load_questions(group_a.yml), [claim_financials.yml, excluded_records.yml])`: per view 35 / 16 (both at least 12); no measure or dimension at 0; no unknown names, no missing type or expected_sql. Remaining problems are set-level only and expected for one file: 51 questions (need 100 for the combined set), cross-view share 0% and type cross_view unused (both from 10c). The wave gate checks the combined set.
