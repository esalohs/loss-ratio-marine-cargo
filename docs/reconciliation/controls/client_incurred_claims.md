# Control profile: client_incurred_claims

* Authority: **authoritative** (ground truth for reconciliation)
* Origin: PDF statements, extracted in wave d0. Extraction report: [client_incurred_claims_extraction.md](client_incurred_claims_extraction.md) (status **pass**, 43/43 statements parsed, 0 failed checks)
* Profiled table: `crb_we_marine_uat.dev_ethan_lee_transform_v2._control_client_incurred_claims`
* Source folder: `/Volumes/crb_we_marine_uat/raw/controls/claims/incurred_by_client/pdf/`
* Declared keys: `client_id`, `underwriting_year`, `currency_code`. Declared measures: `incurred`, `paid`, `outstanding`
* Currency: native (original currency, no conversion). Tolerance: relative 0.001, absolute 1.0
* Declared as_of: 2026-12-20
* Profiled: 2026-12-22, read-only SQL on warehouse `9b2a4bf687b0b607`

## Shape

| Item | Value |
| --- | --- |
| Files (distinct `source_file`) | 43 |
| Rows | 220 |
| Distinct clients | 43 (one statement per client) |
| Distinct underwriting years | 5 (2021 to 2025, all four-digit) |
| Distinct currencies | 3 (EUR, GBP, USD) |
| Distinct (client_id, underwriting_year, currency_code) | 220 = row count, so the declared key is unique |

## Columns

| Column | Type | Role | Nulls |
| --- | --- | --- | --- |
| `client_id` | string | key (from statement text, `Client ID:`) | 0 |
| `underwriting_year` | string | key | 0 |
| `currency_code` | string | key | 0 |
| `incurred` | decimal(38,6) | measure | 0 |
| `paid` | decimal(38,6) | measure | 0 |
| `outstanding` | decimal(38,6) | measure | 0 |
| `source_file`, `sha256`, `page`, `table_index`, `row_index` | string / int | lineage only, not keys or measures | - |

Every declared key and measure exists in the table. `client_id` is a 1 to 4 digit numeric string; `underwriting_year` is a string and needs a cast to compare with integer years.

## Quality

* `incurred = paid + outstanding` holds on all 220 rows (difference > 0.005: 0 rows).
* No negative measure values (0 rows).
* One client has a single row with all measures zero.

## Measure totals (native currency, not additive across currencies)

Overall (mixed currency, shown only as a checksum): incurred 24,668,994; paid 24,598,994; outstanding 70,000.

| Currency | Rows | Clients | Incurred | Paid | Outstanding |
| --- | --- | --- | --- | --- | --- |
| EUR | 63 | 36 | 1,225,526 | 1,225,526 | 0 |
| GBP | 77 | 36 | 1,683,995 | 1,663,995 | 20,000 |
| USD | 80 | 38 | 21,759,473 | 21,709,473 | 50,000 |

| Underwriting year | Rows | Clients | Incurred | Paid | Outstanding |
| --- | --- | --- | --- | --- | --- |
| 2021 | 43 | 41 | 20,973,490 | 20,973,490 | 0 |
| 2022 | 43 | 41 | 662,563 | 662,563 | 0 |
| 2023 | 44 | 42 | 979,397 | 979,397 | 0 |
| 2024 | 45 | 43 | 1,265,432 | 1,195,432 | 70,000 |
| 2025 | 45 | 42 | 788,112 | 788,112 | 0 |

Year and currency totals both add up to the overall checksum. Underwriting year 2021 holds about 85% of incurred, nearly all from client 1 (see below); the design should check whether this is a single large loss (for example a general average claim, which the request asks to track separately).

### By first key (`client_id`, all currencies mixed)

| client_id | Rows | Currencies | UW years | Incurred | Paid | Outstanding |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 13 | 3 | 5 | 21,238,230 | 21,188,230 | 50,000 |
| 2 | 6 | 3 | 3 | 437,630 | 417,630 | 20,000 |
| 4 | 1 | 1 | 1 | 0 | 0 | 0 |
| 2000-2039 (40 clients) | 5 each | 1 to 3 | 5 each | 22,693 to 201,898 each; 2,993,134 together | same as incurred | 0 |

Outstanding is non-zero only for clients 1 and 2 (UW 2024). The per-client totals for 2000-2039 are reproducible with the SQL in the appendix.

## as_of

The declared `as_of` is 2026-12-20. The control table has no statement date column (the extraction reads only the columns and `Client ID` page field configured in `project.yaml`), so the as_of date cannot be checked from the data. All underwriting years (2021 to 2025) are before as_of. **Gap for Gate 1 (informational):** confirm the statements' valuation date, or add a page field for it, so the pipeline compares against source values at the same valuation date (`published.loss_claims_financial_detail.valued_as_of`, `published.claims_stats_policy_summary.valuation_date`, `raw.eclipse_loss.MovementDate` are candidates).

## Key mapping to source identifiers

| Control key | Source table.column | Match rate (distinct control values) | Notes |
| --- | --- | --- | --- |
| `client_id` | `crb_we_di_dev.raw.client_party.party_id` | 43 / 43 (100%) | Best direct match. Local party id |
| `client_id` | `crb_we_di_dev.published.loss_claims.client_party_id` | 43 / 43 (100%) | Same identifier space as `party_id` |
| `client_id` | `crb_we_di_dev.raw.eclipse_loss.GlobalClientId` | 40 / 43 (93%) | Misses ids 1, 2, 4: Eclipse carries the global id |
| `client_id` | `crb_we_di_dev.transform.stg__eclipse_loss.GlobalClientId` | 40 / 43 (93%) | Same as raw |
| `client_id` | `crb_we_di_dev.raw.client_party.global_party_id` | 40 / 43 (93%) | Misses ids 1, 2, 4 |
| `underwriting_year` | no stored column; derived as `year(raw.eclipse_loss.PolicyInception)` | see composite | No column named underwriting / year of account in any source table. Alternative inception columns: `raw.pas_policy.inception`, `published.claim_policy.policy_effective_date` |
| `currency_code` | `crb_we_di_dev.raw.eclipse_loss.CurrencyCode` | see composite | Also `pas_policy.currency_code`, `loss_claims_financial_detail.currency_code` |
| full key | `client_party.party_id` -> `global_party_id` -> `eclipse_loss.GlobalClientId`, `year(PolicyInception)`, `CurrencyCode` | **220 / 220 (100%)** | Direct (no party mapping) composite match is 200 / 220; the 20 misses are all rows of clients 1, 2, 4 |

`raw.client_party` has 48 rows, 48 distinct `party_id`. Five rows have `party_id <> global_party_id`: 1 -> 1001, 101 -> 1001, 2 -> 1002, 3 -> 1003, 4 -> 1004. Two local parties (1 and 101) share global id 1001, and 101 is not in the control. **Question for Gate 1:** does the control's client 1 include party 101's claims (group at global id) or not (local party only)? This decides whether the client grain is `party_id` or `global_party_id`.

The key mapping is a match on key values only; measure reconciliation is session 26's job.

## Appendix: SQL used

Control table `C` = `crb_we_marine_uat.dev_ethan_lee_transform_v2._control_client_incurred_claims`.

Shape, nulls, identity:

```sql
SELECT COUNT(*), COUNT(DISTINCT source_file), COUNT(DISTINCT client_id), COUNT(DISTINCT underwriting_year),
  COUNT(DISTINCT currency_code), COUNT(DISTINCT struct(client_id, underwriting_year, currency_code)),
  SUM(CASE WHEN client_id IS NULL THEN 1 ELSE 0 END), -- same for each key and measure
  SUM(CASE WHEN abs(incurred - paid - outstanding) > 0.005 THEN 1 ELSE 0 END),
  MIN(underwriting_year), MAX(underwriting_year),
  SUM(CASE WHEN incurred < 0 OR paid < 0 OR outstanding < 0 THEN 1 ELSE 0 END)
FROM C;
```

Totals by currency, year and client:

```sql
SELECT currency_code, COUNT(*), COUNT(DISTINCT client_id), SUM(incurred), SUM(paid), SUM(outstanding) FROM C GROUP BY currency_code;
SELECT underwriting_year, COUNT(*), COUNT(DISTINCT client_id), SUM(incurred), SUM(paid), SUM(outstanding) FROM C GROUP BY underwriting_year;
SELECT client_id, COUNT(*), COUNT(DISTINCT currency_code), COUNT(DISTINCT underwriting_year), SUM(incurred), SUM(paid), SUM(outstanding)
FROM C GROUP BY client_id ORDER BY CAST(client_id AS INT);
```

Single-column key match (repeated per candidate column):

```sql
WITH c AS (SELECT DISTINCT client_id FROM C)
SELECT COUNT(*) AS ctl_keys,
  SUM(CASE WHEN EXISTS (SELECT 1 FROM crb_we_di_dev.raw.client_party s WHERE CAST(s.party_id AS STRING) = c.client_id) THEN 1 ELSE 0 END) AS matched
FROM c;
```

Composite key match through the party mapping:

```sql
WITH c AS (SELECT DISTINCT client_id, underwriting_year, currency_code FROM C),
m AS (SELECT c.*, CAST(p.global_party_id AS STRING) gid FROM c
      LEFT JOIN crb_we_di_dev.raw.client_party p ON CAST(p.party_id AS STRING) = c.client_id),
s AS (SELECT DISTINCT CAST(GlobalClientId AS STRING) cid, CAST(year(PolicyInception) AS STRING) uw, CurrencyCode ccy
      FROM crb_we_di_dev.raw.eclipse_loss)
SELECT COUNT(*) ctl_keys, SUM(CASE WHEN gid IS NULL THEN 1 ELSE 0 END) no_party,
  SUM(CASE WHEN EXISTS (SELECT 1 FROM s WHERE s.cid = m.gid AND s.uw = m.underwriting_year AND s.ccy = m.currency_code) THEN 1 ELSE 0 END) matched_composite
FROM m;
```

The direct composite test is the same query with `s.cid = c.client_id` and no party join.
