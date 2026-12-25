# Profile: crb_we_di_dev.raw.pas_policy

* Rows: 219 | Size: 4123 bytes | Files: 1 | Figures: exact
* Grain: one row per PAS policy (premium record) | Primary key: `policy_id` (verified by pattern C: 0 duplicate groups; `policy_number` is also unique and never null) | Role: fact (premium)
* Update cadence: static (one load). DESCRIBE HISTORY data commits: 2 (CREATE OR REPLACE TABLE, WRITE), last data write 2026-12-20 14:42 UTC, 0 h apart. information_schema `last_altered` 2026-12-20 16:33 UTC.
* System: Claims and policy sources. Table type MANAGED (Delta), no clustering or partitioning, no declared constraints.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| policy_id | int | 0.0 | 219 | 1.0 | key | referenced by claim_policy.pas_policy_id |
| policy_number | string | 0.0 | 219 | 1.0 | key (alternate) | avg length 8 |
| inception | date | 0.0 | 6 | 0.027 | date | underwriting year basis (open Gate 1 question) |
| expiration | date | 0.0 | 6 | 0.027 | date | |
| insured_name | string | 0.0 | 44 | 0.201 | text | sensitive (values withheld); avg length 28.9 |
| client_name | string | 0.0 | 4 | 0.018 | dimension | sensitive (values withheld): values are also client_party.party_name values; avg length 17.9 |
| risk_covered | string | 0.0 | 1 | 0.005 | dimension | class of business proxy |
| hereto_share_pct | decimal(9,4) | 0.0 | 1 | 0.005 | measure | constant 100 |
| gross_premium | decimal(19,4) | 0.0 | 3 | 0.014 | measure | written premium, policy level |
| currency_code | string | 0.0 | 1 | 0.005 | fk | as-of FX lookup key |

## Value distributions
* inception: 2021-01-01 (42), 2022-01-01 (43), 2023-01-01 (44), 2024-01-01 (44), 2025-01-01 (44), 2026-01-01 (2). Range 2021-01-01..2026-01-01.
* expiration: 2021-12-31..2026-12-31, same counts by year as inception (annual terms).
* client_name: 4 values; counts 204, 5, 5, 5 (values withheld).
* gross_premium: 500000 (214), 1000000 (4), 25000000 (1); min 500000, max 25000000, avg 621004.57.
* hereto_share_pct: 100.0000 on all 219 rows.
* policy_id: min 12021, max 500199.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| policy_id | referenced by crb_we_di_dev.published.claim_policy.pas_policy_id | 0.0 (0 unreferenced policies) | one_to_one |
| currency_code (as of inception) | crb_we_di_dev.raw.fx_rates (rate_type = 'ECLIPSE', latest effective_date <= inception) | 0.0 | many_to_one |

## Coded values
* risk_covered: `CARGO INTERNATIONAL` 219. meaning: not confirmed (class of business term lists it; no hull or liability code exists).
* currency_code: `USD` 219.

## Lineage
upstream_tables 0, downstream_tables 10, entity_types 3, last_seen 2026-12-25 (system.access.table_lineage, 90 days).

## Usage
queries_30d 100, users_30d 2 (84 distinct query shapes). Common join columns: policy_id, currency_code. Common filter columns: policy_id.

## Data quality flags
* Premium is written, not earned; no earning dates beyond inception/expiration.
* 2 policies incept in 2026 (immature, no claims yet).
* Single currency (USD) and single share (100%).

## Materialization signals
* hot_table (queries_30d 100, top 2 of 6).
* multi_join: loss ratio needs this table with claim_policy, loss_claims and loss_claims_financial_detail.
