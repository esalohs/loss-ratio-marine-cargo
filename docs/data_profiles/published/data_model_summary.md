# Data Model Summary — marine_cargo_loss_ratio (published layer)

## Tables
| table | rows | grain | primary_key | role | profile |
|---|---|---|---|---|---|
| crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss | 670 | one row per claim, currency and interest | (claim_id, currency_code, interest) | fact | [claim_loss](claim_loss.md) |
| crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss_by_client_year_currency | 220 | one row per client, underwriting year and currency | (client_party_id, underwriting_year, currency_code) | fact (aggregated) | [claim_loss_by_client_year_currency](claim_loss_by_client_year_currency.md) |
| crb_we_marine_uat.dev_ethan_lee_published_v2.dim_client | 48 | one row per client party | client_party_id | dimension | [dim_client](dim_client.md) |
| crb_we_marine_uat.dev_ethan_lee_published_v2.dim_policy | 219 | one row per policy | policy_id | dimension | [dim_policy](dim_policy.md) |
| crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio | 219 | one row per policy | policy_id | fact | [policy_loss_ratio](policy_loss_ratio.md) |

## Entity-relationship diagram
```mermaid
erDiagram
  DIM_CLIENT ||--o{ CLAIM_LOSS : "client_party_id = client_party_id"
  DIM_CLIENT ||--o{ CLAIM_LOSS_BY_CLIENT_YEAR_CURRENCY : "client_party_id = client_party_id"
  DIM_CLIENT ||--o{ DIM_POLICY : "client_party_id = client_party_id"
  DIM_CLIENT ||--o{ POLICY_LOSS_RATIO : "client_party_id = client_party_id"
  DIM_POLICY ||--o{ CLAIM_LOSS : "policy_id = policy_id"
  DIM_POLICY ||--|| POLICY_LOSS_RATIO : "policy_id = policy_id"
  POLICY_LOSS_RATIO ||--o{ CLAIM_LOSS : "policy_id = policy_id"
```

## Joins
| left | right | keys | verified_cardinality | orphan_rate | query_used |
|---|---|---|---|---|---|
| claim_loss | dim_policy | policy_id = policy_id | many_to_one | 0.0 | WITH l AS (SELECT policy_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss GROUP BY policy_id), r AS (SELECT policy_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.dim_policy GROUP BY policy_id) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |
| claim_loss | dim_client | client_party_id = client_party_id | many_to_one | 0.0 | WITH l AS (SELECT client_party_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss GROUP BY client_party_id), r AS (SELECT client_party_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.dim_client GROUP BY client_party_id) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |
| claim_loss | policy_loss_ratio | policy_id = policy_id | many_to_one | 0.0 | WITH l AS (SELECT policy_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss GROUP BY policy_id), r AS (SELECT policy_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio GROUP BY policy_id) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |
| policy_loss_ratio | dim_policy | policy_id = policy_id | one_to_one | 0.0 | WITH l AS (SELECT policy_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio GROUP BY policy_id), r AS (SELECT policy_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.dim_policy GROUP BY policy_id) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |
| policy_loss_ratio | dim_client | client_party_id = client_party_id | many_to_one | 0.0 | WITH l AS (SELECT client_party_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio GROUP BY client_party_id), r AS (SELECT client_party_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.dim_client GROUP BY client_party_id) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |
| dim_policy | dim_client | client_party_id = client_party_id | many_to_one | 0.0 | WITH l AS (SELECT client_party_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.dim_policy GROUP BY client_party_id), r AS (SELECT client_party_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.dim_client GROUP BY client_party_id) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |
| claim_loss_by_client_year_currency | dim_client | client_party_id = client_party_id | many_to_one | 0.0 | WITH l AS (SELECT client_party_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss_by_client_year_currency GROUP BY client_party_id), r AS (SELECT client_party_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.dim_client GROUP BY client_party_id) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |

## Materialization candidates
| table_or_join | signals | suggested dimensions | note |
|---|---|---|---|
| (none) | | | All tables are under 10M rows; no multi-join KPIs requiring 3+ tables beyond what policy_loss_ratio pre-aggregates; usage is low (new tables). |

## Data quality flags
| table | column | issue | impact on metric views |
|---|---|---|---|
| claim_loss | conveyance | Always 'unknown' (no source) | Filter/group by conveyance is not useful until a source is provided |
| claim_loss | recoveries, recoveries_usd | Always 0 | net = gross today; synthesis should still define both but note |
| policy_loss_ratio | conveyance | Always 'unknown' | Same as claim_loss |
| dim_client | global_party_id | 2 parties share 1 global id (47 distinct vs 48 rows) | Do not use global_party_id as a unique key |
| dim_policy | inception | 2 policies with 2026-01-01 inception | Verify if real or test; affects UW year 2026 |

## Not available
| check | tables | reason |
|---|---|---|
| DESCRIBE DETAIL | all 5 | EXPECT_TABLE_NOT_VIEW.NO_ALTERNATIVE: these are materialized views |
| DESCRIBE HISTORY | all 5 | EXPECT_TABLE_NOT_VIEW.NO_ALTERNATIVE: these are materialized views |
| Declared constraints | all 5 | No PK/FK constraints declared in information_schema.table_constraints |
| Common join/filter columns (usage) | all 5 | Usage sample not diverse (2–3 distinct query shapes per table, threshold 5) |
