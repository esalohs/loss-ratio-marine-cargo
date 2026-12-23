# Benchmark group B notes (session 10b, wave 6)

Build run 805753520535037. SDK wheel `0.1.14` (`__version__` 0.1.14). Checked 2026-12-23.

## View group B

`ontology-metric-views/metric_views/manifest.json` has 3 views. Sorted by name, the first half (`n // 2` = 1 view) is group A (`mv_marine_cargo_loss_ratio_claims`) and the second half is group B:

* `mv_marine_cargo_loss_ratio_client_statement`: 16 questions (b-001 to b-016)
* `mv_marine_cargo_loss_ratio_policy_loss_ratio`: 32 questions (b-101 to b-132)

Single-view questions only (no `cross_view` type). Ids are prefixed `b-`.

## expected_sql statement states

Each `expected_sql` was rendered with `${target_catalog}.${target_schema}` = the resolved target in `docs/registration/resolved_target.json` and run read-only (SELECT only) on the project warehouse from `sdk_config.json`. The file was then re-loaded with `benchmark.load_questions` and every statement run again from the file: 48 of 48 SUCCEEDED, each returned at least one row.

| id | state | rows |
|---|---|---|
| b-001 | SUCCEEDED | 3 |
| b-002 | SUCCEEDED | 15 |
| b-003 | SUCCEEDED | 15 |
| b-004 | SUCCEEDED | 3 |
| b-005 | SUCCEEDED | 2 |
| b-006 | SUCCEEDED | 10 |
| b-007 | SUCCEEDED | 13 |
| b-008 | SUCCEEDED | 12 |
| b-009 | SUCCEEDED | 5 |
| b-010 | SUCCEEDED | 5 |
| b-011 | SUCCEEDED | 1 |
| b-012 | SUCCEEDED | 3 |
| b-013 | SUCCEEDED | 3 |
| b-014 | SUCCEEDED | 5 |
| b-015 | SUCCEEDED | 41 |
| b-016 | SUCCEEDED | 3 |
| b-101 | SUCCEEDED | 1 |
| b-102 | SUCCEEDED | 6 |
| b-103 | SUCCEEDED | 6 |
| b-104 | SUCCEEDED | 6 |
| b-105 | SUCCEEDED | 6 |
| b-106 | SUCCEEDED | 3 |
| b-107 | SUCCEEDED | 6 |
| b-108 | SUCCEEDED | 6 |
| b-109 | SUCCEEDED | 6 |
| b-110 | SUCCEEDED | 6 |
| b-111 | SUCCEEDED | 6 |
| b-112 | SUCCEEDED | 10 |
| b-113 | SUCCEEDED | 5 |
| b-114 | SUCCEEDED | 1 |
| b-115 | SUCCEEDED | 2 |
| b-116 | SUCCEEDED | 10 |
| b-117 | SUCCEEDED | 1 |
| b-118 | SUCCEEDED | 2 |
| b-119 | SUCCEEDED | 1 |
| b-120 | SUCCEEDED | 1 |
| b-121 | SUCCEEDED | 1 |
| b-122 | SUCCEEDED | 6 |
| b-123 | SUCCEEDED | 6 |
| b-124 | SUCCEEDED | 44 |
| b-125 | SUCCEEDED | 1 |
| b-126 | SUCCEEDED | 1 |
| b-127 | SUCCEEDED | 6 |
| b-128 | SUCCEEDED | 44 |
| b-129 | SUCCEEDED | 6 |
| b-130 | SUCCEEDED | 6 |
| b-131 | SUCCEEDED | 2 |
| b-132 | SUCCEEDED | 1 |

## Coverage (this file only, against the two group B view YAMLs)

`benchmark.coverage(load_questions(group_b.yml), [client_statement.yml, policy_loss_ratio.yml])`:

* 48 questions; per view: client_statement 16, policy_loss_ratio 32 (minimum 12 each: met).
* Every measure (22) and every dimension (16) of the two views is tagged at least once (no zero counts).
* Type mix: breakdown 8, edge 6, filter 9, ratio 8, simple 6, synonym 6, time 5.
* Remaining problems are set-level and owned by the combined set (10a, 10c, wave gate): total below 100, cross-view share 0%, type `cross_view` unused.

At the time of this check, `group_a.yml` and `cross_view.yml` existed but did not yet load as question lists (parallel sessions still writing), so the combined coverage was not evaluated here. No `b-` id can clash with the `a-` / `x-` prefixes.

## Data notes for reviewers

* Underwriting year 2026 has premium (2 policies) and no incurred loss: b-126 expects that row with a loss ratio of 0.
* Recoveries are 0 today, so gross and net incurred match (b-127 expects 0 recoveries).
* Every policy is USD-premium, ECLIPSE rate, one valuation date (b-119, b-121, b-125 return one row).
* Statement measures are in original currency; every amount question groups or filters by `Original Currency`.
