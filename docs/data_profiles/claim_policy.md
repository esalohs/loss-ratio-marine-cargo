# Profile: crb_we_di_dev.published.claim_policy

* Rows: 219 | Size: not available (DESCRIBE DETAIL: EXPECT_TABLE_NOT_VIEW, materialized view) | Files: not available | Figures: exact
* Grain: one row per claim-side policy register entry, linked to exactly one PAS policy | Primary key: `claim_policy_id` (verified by pattern C: 0 duplicate groups; `pas_policy_id` and `policy_number` are also unique) | Role: bridge (loss_claims to pas_policy)
* Update cadence: pipeline materialized view, refreshed once in view; DESCRIBE HISTORY not available (EXPECT_TABLE_NOT_VIEW). information_schema `last_altered` 2026-12-20 14:43 UTC; `etl_updated_date` has one value (2026-12-20 14:43).
* System: Claims and policy sources. No declared constraints.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| claim_policy_id | bigint | 0.0 | 219 | 1.0 | key | referenced by loss_claims.claim_policy_id |
| claim_policy_key | string | 0.0 | 219 | 1.0 | key (alternate) | sensitive (values withheld): free-text rule (unique, avg length 36) |
| pas_policy_id | bigint | 0.0 | 219 | 1.0 | fk | to pas_policy.policy_id |
| policy_number | string | 0.0 | 219 | 1.0 | key (alternate) | avg length 8 |
| placement_id | string | 0.0 | 44 | 0.201 | dimension | 5 policies per placement at most |
| policy_effective_date | date | 0.0 | 6 | 0.027 | date | same distribution as pas_policy.inception |
| policy_expiration_date | date | 0.0 | 6 | 0.027 | date | |
| etl_updated_date | timestamp | 0.0 | 1 | 0.005 | date | load timestamp |

## Value distributions
* policy_effective_date: 2021 42, 2022 43, 2023 44, 2024 44, 2025 44, 2026 2 (all 1 January). Range 2021-01-01..2026-01-01.
* policy_expiration_date: 2021-12-31..2026-12-31.
* placement_id: 44 values; the top values have 5 rows each.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| pas_policy_id | crb_we_di_dev.raw.pas_policy.policy_id | 0.0 | one_to_one |
| claim_policy_id | referenced by crb_we_di_dev.published.loss_claims.claim_policy_id (10 of 219 keys unreferenced, 0.0457) | 0.0 | many_to_one (from loss_claims) |

## Coded values
No code-like columns listed by a glossary term.

## Lineage
upstream_tables 1, downstream_tables 3, entity_types 3, last_seen 2026-12-25.

## Usage
queries_30d 89, users_30d 2 (84 distinct query shapes). Common join columns: claim_policy_id, pas_policy_id. Common filter columns: none.

## Data quality flags
* 10 policies have no claim (nil-claim policies); keep them so their premium stays in the denominator.

## Materialization signals
* multi_join (bridge on the premium-to-claims path).
