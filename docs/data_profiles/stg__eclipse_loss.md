# Profile: crb_we_di_dev.transform.stg__eclipse_loss

* Rows: 4471 | Size: n/a (materialized view: DESCRIBE DETAIL not supported) | Files: n/a | Figures: exact
* Grain: one row per claim participation movement and interest (LossId) | Primary key: LossId (verified by pattern C: 0 duplicate keys, 0 null key rows; (part_id, mv_id, interest) is also unique) | Role: fact
* Update cadence: materialized view; DESCRIBE HISTORY not supported (EXPECT_TABLE_NOT_VIEW). Last refresh 2026-12-20 (information_schema.tables.last_altered)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| source_catalog | string | 0.0 | 1 | 0.0002 | dimension | single value |
| source_schema | string | 0.0 | 1 | 0.0002 | dimension | single value |
| LossId | string | 0.0 | 4471 | 1.0 | key | sensitive (values withheld) |
| LossKey | string | 0.0 | 4471 | 1.0 | key (alternate) | sensitive (values withheld) |
| DataSourceInstanceId | int | 0.0 | 1 | 0.0002 | fk | single value |
| GlobalClientId | int | 0.0 | 43 | 0.0096 | fk |  |
| PolicyNumber | string | 0.0 | 209 | 0.0467 | fk |  |
| PolicyInception | date | 0.0 | 5 | 0.0011 | date |  |
| PolicyExpiration | date | 0.0 | 5 | 0.0011 | date |  |
| CarrierClaimNumber | string | 0.0 | 447 | 0.1 | fk |  |
| BrokerClaimNumber | string | 0.0 | 223 | 0.0499 | fk |  |
| ClaimDescription | string | 0.0 | 2 | 0.0004 | text | sensitive (values withheld) |
| ClaimStatus | string | 0.0 | 2 | 0.0004 | dimension |  |
| ClassOfBusiness | string | 0.0 | 1 | 0.0002 | dimension | single value |
| ClaimType | string | 0.0 | 1 | 0.0002 | dimension | single value |
| CleansedClientName | string | 0.0 | 45 | 0.0101 | dimension | name column (values withheld) |
| ClientName | string | 0.0 | 45 | 0.0101 | dimension | name column (values withheld) |
| IncidentDate | date | 0.0 | 5 | 0.0011 | date |  |
| IncidentEndDate | date | 1.0 | 0 | 0.0 | date | always null |
| DateClaimOpened | date | 0.0 | 5 | 0.0011 | date |  |
| ClaimsReported | timestamp | 0.0 | 5 | 0.0011 | date |  |
| LocationName | string | 0.0 | 2 | 0.0004 | dimension | name column (values withheld) |
| DetailedLossLocation | string | 0.0 | 2 | 0.0004 | dimension |  |
| CATStartdate | date | 1.0 | 0 | 0.0 | date | always null |
| CATEnddate | date | 1.0 | 0 | 0.0 | date | always null |
| lloydscatastrophecode | string | 1.0 | 0 | 0.0 | dimension | always null |
| ParticipationName | string | 0.0 | 2 | 0.0004 | text | sensitive (values withheld) |
| ParticipationDescription | string | 0.0 | 1 | 0.0002 | text | sensitive (values withheld); single value |
| ParticipationType | string | 0.0 | 3 | 0.0007 | dimension |  |
| PaidIndemnity | decimal(19,4) | 0.0 | 877 | 0.1962 | measure |  |
| OutstandingClaim | decimal(19,4) | 0.0 | 5 | 0.0011 | measure |  |
| TotalIncurred | decimal(19,4) | 0.0 | 1914 | 0.4281 | measure |  |
| PaidFees | decimal(19,4) | 0.0 | 295 | 0.066 | measure |  |
| OutStandingFees | decimal(19,4) | 0.0 | 4 | 0.0009 | measure |  |
| RecoverySalvage | decimal(19,4) | 0.0 | 1 | 0.0002 | measure | single value |
| RecoverySubrogation | decimal(19,4) | 0.0 | 1 | 0.0002 | measure | single value |
| RecoveryIndemnity | decimal(19,4) | 0.0 | 1 | 0.0002 | measure | single value |
| RecoveryEstimated | decimal(19,4) | 0.0 | 1 | 0.0002 | measure | single value |
| RiskCode | string | 0.0 | 1 | 0.0002 | dimension | single value |
| CurrencyCode | string | 0.0 | 3 | 0.0007 | dimension |  |
| ActualSettlementDate | date | 0.0098 | 21 | 0.0047 | date |  |
| MovementDate | date | 0.0 | 21 | 0.0047 | date |  |
| IsActive | boolean | 0.0 | 2 | 0.0004 | dimension |  |
| PASPolicyId | int | 0.0 | 209 | 0.0467 | fk |  |
| PASPolicySectionId | int | 0.0 | 209 | 0.0467 | fk |  |
| LastUpdatedDate | timestamp | 0.0 | 21 | 0.0047 | date |  |
| ConsistencyGrade | string | 0.0 | 1 | 0.0002 | dimension | single value |
| Error_Details | string | 1.0 | 0 | 0.0 | dimension | always null |
| IsInconsistent | int | 0.0 | 1 | 0.0002 | dimension | single value |
| part_id | string | 0.0 | 447 | 0.1 | fk |  |
| mv_id | string | 0.0 | 5 | 0.0011 | fk |  |
| interest | string | 0.0 | 3 | 0.0007 | dimension |  |

## Value distributions

* `PolicyInception`: min 2021-01-01, max 2025-01-01
* `PolicyExpiration`: min 2021-12-31, max 2025-12-31
* `IncidentDate`: min 2021-02-15, max 2025-02-15
* `DateClaimOpened`: min 2021-02-20, max 2025-02-20
* `ClaimsReported`: min 2021-02-20 10:00:00, max 2025-02-20 10:00:00
* `PaidIndemnity`: min -12000000.0000, max 12000000.0000, avg 4.07
* `OutstandingClaim`: min 0.0000, max 29400.0000, avg 15.21
* `TotalIncurred`: min -12006000.0000, max 12006000.0000, avg 41.47
* `PaidFees`: min -6000.0000, max 6000.0000, avg 10.67
* `OutStandingFees`: min 0.0000, max 600.0000, avg 11.52
* `RecoverySalvage`, `RecoverySubrogation`, `RecoveryIndemnity`, `RecoveryEstimated`: min 0.0000, max 0.0000
* `ActualSettlementDate`: min 2021-03-01, max 2026-01-15
* `MovementDate`: min 2021-03-01, max 2026-01-15
* `LastUpdatedDate`: min 2021-03-01 12:00:00, max 2026-01-15 12:00:00
* `IsInconsistent`: min 0, max 0

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| BrokerClaimNumber | published.loss_claims.broker_claim_number (stg_to_loss_claims, from left) | 0.0 (orphan) | many_to_one |
| BrokerClaimNumber, CurrencyCode, interest | transform.int__eclipse_claims_rebuilt.BrokerClaimNumber, CurrencyCode, interest (stg_to_claims_rebuilt, from left) | 0.0 (orphan) | many_to_one |
| PASPolicyId | raw.pas_policy.policy_id (stg_to_pas_policy, from left) | 0.0 (orphan) | many_to_one |
| PolicyNumber | raw.pas_policy.policy_number (stg_to_pas_policy_by_number, from left) | 0.0 (orphan) | many_to_one |
| GlobalClientId | raw.client_party.global_party_id (stg_to_client_party_global, from left, failed) | 0.0 (orphan) | many_to_many |
| GlobalClientId | raw.client_party.party_id (stg_to_client_party, from left, failed) | 0.1053 (orphan) | many_to_one |
| CurrencyCode as of MovementDate | raw.fx_rates.currency_code, rate_type = 'ECLIPSE' (stg_movement_fx_eclipse, from left) | 0.0 (orphan) | many_to_one |

## Coded values

Every non-sensitive column with fewer than 20 distinct short values (this covers the columns named under `## Values from EDA` in docs/semantics/). Meanings: not confirmed unless stated.

* `DataSourceInstanceId`: 50000 (4471) - meaning: not confirmed
* `ClaimStatus`: Closed (4427), Open (44) - meaning: not confirmed
* `ClassOfBusiness`: Marine Cargo (4471) - meaning: not confirmed
* `ClaimType`: Cargo (4471) - meaning: not confirmed
* `DetailedLossLocation`: 2 values (2242 and 2229 rows) - meaning: not confirmed
* `ParticipationType`: UW (2239), Consortium (1121), Pool (1111) - meaning: not confirmed
* `RiskCode`: V (4471) - meaning: not confirmed
* `CurrencyCode`: USD (1669), GBP (1542), EUR (1260) - meaning: ISO 4217 currency codes
* `IsActive`: False (4016), True (455) - meaning: not confirmed
* `ConsistencyGrade`: High (4471) - meaning: not confirmed
* `IsInconsistent`: 0 (4471) - meaning: not confirmed
* `mv_id`: 0000 (1338), 0001 (1338), 0002 (1338), 0003 (451), 0004 (6) - meaning: not confirmed (movement sequence)
* `interest`: cargo (1782), expenses (1347), general average (1342) - meaning: not confirmed

## Lineage

upstream_tables: 1, downstream_tables: 9, entity_types: 3, last_seen: 2026-12-22 (system.access.table_lineage, last 90 days, counts only)

## Usage

queries_30d: 21, users_30d: 2 (system.query.history, word-boundary rlike). Common join/filter columns: `BrokerClaimNumber`, `PolicyNumber`, `PaidIndemnity`, `PaidFees`, `CurrencyCode`, `MovementDate`, `LastUpdatedDate`, `part_id`, `mv_id`, `interest`

## Declared constraints

none (information_schema.table_constraints returned 0 rows)

## Data quality flags

* `IncidentEndDate`, `CATStartdate`, `CATEnddate`, `lloydscatastrophecode`, `Error_Details` are always null.
* Recovery columns (`RecoverySalvage`, `RecoverySubrogation`, `RecoveryIndemnity`, `RecoveryEstimated`) are 0 on every row: net equals gross in this data.
* Movement measures include reversals (`PaidIndemnity` and `TotalIncurred` range from negative to positive); summing `IsActive` rows nets paid indemnity plus fees to 10.00. Use the movement rule from the design, not a plain sum.
* `IsActive` = true on 455 of 4,471 rows (445 cargo, 6 expenses, 4 general average); general average is mostly in inactive rows (1,338 of 1,342).
* `ActualSettlementDate` null on 0.98% of rows.
* `GlobalClientId` is not `client_party.party_id` (471 orphan rows) and matches a non-unique `global_party_id`; take the client from `published.loss_claims`.
* 82 rows of the excluded `raw.eclipse_loss` (by `LossId`) are not in this table: they belong to 4 broker claims none of which appear here (10 of the 82 are active), so staging filters whole claims, not single movements.
* No conveyance or transport mode column.

## Materialization signals

`fan_out` (many_to_one to loss_claims, claims_rebuilt and pas_policy; premium read through it double counts); `filter_columns`: `interest`, `CurrencyCode`, `mv_id`.
