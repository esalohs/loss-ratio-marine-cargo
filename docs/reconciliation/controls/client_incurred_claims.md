# Control profile: client_incurred_claims

* Session 21, wave d1, run 909590391155733, 2026-12-25. Read-only.
* Authority: **authoritative** (ground truth for reconciliation). Tolerance: relative 0.001, absolute 1.0.
* Origin: `pdf`. Folder: `/Volumes/crb_we_marine_uat/raw/controls/claims/incurred_by_client/pdf/`.
* Profiled table (written by wave d0 `extract-controls`): `crb_we_marine_uat.dev_ethan_lee_marine_cargo_transform._control_client_incurred_claims`.
* Extraction report: [client_incurred_claims_extraction.md](client_incurred_claims_extraction.md), status **pass** (43/43 statements parsed, 0 failed checks on parse, table, page_fields, numbers, null_keys, cross_foot, identities, duplicate_keys). No extraction data gap.
* Declared currency: `native` (amounts in the row's `currency_code`, no FX). Declared as_of: `2026-12-20`.

## Structure

| Item | Value |
| --- | --- |
| Statements (files) | 43 (`source_file`; one client per statement) |
| Rows | 220 |
| Distinct keys (client_id, underwriting_year, currency_code) | 220 (unique) |

| Column | Type | Role | Nulls |
| --- | --- | --- | --- |
| `client_id` | string | key (from statement text `Client ID:`) | 0 |
| `underwriting_year` | string | key | 0 |
| `currency_code` | string | key | 0 |
| `incurred` | decimal(38,6) | measure | 0 |
| `paid` | decimal(38,6) | measure | 0 |
| `outstanding` | decimal(38,6) | measure | 0 |
| `source_file`, `sha256`, `page`, `table_index`, `row_index` | string, string, int, int, int | lineage (not keys or measures) | - |

Every declared key (`client_id`, `underwriting_year`, `currency_code`) and measure (`incurred`, `paid`, `outstanding`) exists in the table. No data gap.

Notes for the design:
* All three keys are strings. `client_id` is a 1-4 digit number in text form; `underwriting_year` is a 4-digit year in text form. Cast the source side to string (or the control side to int) before joining.
* Identity `incurred = paid + outstanding` holds on all 220 rows (0 failures). No negative amounts.

## Measure totals (overall)

| Measure | Total (mixed native currencies) |
| --- | --- |
| incurred | 24,668,994 |
| paid | 24,598,994 |
| outstanding | 70,000 |

The overall total adds different currencies; compare by currency (below), never as one number.

## By currency

| currency_code | Rows | Incurred | Paid | Outstanding |
| --- | --- | --- | --- | --- |
| EUR | 63 | 1,225,526 | 1,225,526 | 0 |
| GBP | 77 | 1,683,995 | 1,663,995 | 20,000 |
| USD | 80 | 21,759,473 | 21,709,473 | 50,000 |

## By underwriting year

| underwriting_year | Rows | Clients |
| --- | --- | --- |
| 2021 | 43 | 41 |
| 2022 | 43 | 41 |
| 2023 | 44 | 42 |
| 2024 | 45 | 43 |
| 2025 | 45 | 42 |

## Date range against as_of

* Underwriting years 2021-2025, all before as_of 2026-12-20. The table has no date column.
* Every one of the 43 statements prints `Valuation date: 2026-12-20` and `Basis: gross, native currency` (checked on the parse output `_control_client_incurred_claims_parsed`, 43/43). The valuation date equals the declared as_of.

## Totals by first key (client_id)

43 clients: IDs 1, 2, 4 and 2000-2039. Client 1 holds 86% of incurred and all of the outstanding is on clients 1 and 2. Client 4 has one USD row of zero.

| client_id | Rows | Currencies | Incurred | Paid | Outstanding |
| --- | --- | --- | --- | --- | --- |
| 1 | 13 | EUR,GBP,USD | 21,238,230 | 21,188,230 | 50,000 |
| 2 | 6 | EUR,GBP,USD | 437,630 | 417,630 | 20,000 |
| 4 | 1 | USD | 0 | 0 | 0 |
| 2000 | 5 | EUR,GBP,USD | 122,184 | 122,184 | 0 |
| 2001 | 5 | EUR,GBP | 139,437 | 139,437 | 0 |
| 2002 | 5 | EUR,GBP | 38,279 | 38,279 | 0 |
| 2003 | 5 | EUR,GBP,USD | 40,379 | 40,379 | 0 |
| 2004 | 5 | EUR,GBP,USD | 87,549 | 87,549 | 0 |
| 2005 | 5 | EUR,GBP,USD | 63,225 | 63,225 | 0 |
| 2006 | 5 | GBP,USD | 92,451 | 92,451 | 0 |
| 2007 | 5 | EUR,GBP,USD | 86,882 | 86,882 | 0 |
| 2008 | 5 | EUR,GBP,USD | 36,360 | 36,360 | 0 |
| 2009 | 5 | EUR,USD | 97,509 | 97,509 | 0 |
| 2010 | 5 | EUR,GBP,USD | 22,693 | 22,693 | 0 |
| 2011 | 5 | EUR,GBP,USD | 23,573 | 23,573 | 0 |
| 2012 | 5 | EUR,GBP,USD | 112,948 | 112,948 | 0 |
| 2013 | 5 | EUR,GBP,USD | 201,898 | 201,898 | 0 |
| 2014 | 5 | EUR,GBP | 101,538 | 101,538 | 0 |
| 2015 | 5 | EUR,USD | 136,356 | 136,356 | 0 |
| 2016 | 5 | EUR,GBP,USD | 76,207 | 76,207 | 0 |
| 2017 | 5 | EUR,GBP,USD | 120,341 | 120,341 | 0 |
| 2018 | 5 | EUR,GBP,USD | 25,198 | 25,198 | 0 |
| 2019 | 5 | EUR,GBP,USD | 64,403 | 64,403 | 0 |
| 2020 | 5 | EUR,GBP,USD | 44,783 | 44,783 | 0 |
| 2021 | 5 | EUR,GBP,USD | 31,356 | 31,356 | 0 |
| 2022 | 5 | EUR,GBP,USD | 55,234 | 55,234 | 0 |
| 2023 | 5 | EUR,GBP,USD | 84,611 | 84,611 | 0 |
| 2024 | 5 | EUR,GBP,USD | 80,514 | 80,514 | 0 |
| 2025 | 5 | EUR,GBP,USD | 35,177 | 35,177 | 0 |
| 2026 | 5 | GBP,USD | 41,589 | 41,589 | 0 |
| 2027 | 5 | GBP,USD | 34,174 | 34,174 | 0 |
| 2028 | 5 | EUR,GBP,USD | 40,470 | 40,470 | 0 |
| 2029 | 5 | EUR,GBP,USD | 26,149 | 26,149 | 0 |
| 2030 | 5 | EUR,GBP,USD | 45,117 | 45,117 | 0 |
| 2031 | 5 | EUR,GBP | 76,402 | 76,402 | 0 |
| 2032 | 5 | EUR,USD | 60,001 | 60,001 | 0 |
| 2033 | 5 | EUR,USD | 78,290 | 78,290 | 0 |
| 2034 | 5 | EUR,USD | 138,285 | 138,285 | 0 |
| 2035 | 5 | EUR,GBP | 101,632 | 101,632 | 0 |
| 2036 | 5 | USD | 57,497 | 57,497 | 0 |
| 2037 | 5 | EUR,GBP,USD | 123,956 | 123,956 | 0 |
| 2038 | 5 | GBP,USD | 89,404 | 89,404 | 0 |
| 2039 | 5 | GBP,USD | 59,083 | 59,083 | 0 |

## Key mapping to source identifiers

Match rate = distinct control key values found in the source column / distinct control key values. All control keys were tested (43 client ids, 5 years, 3 currencies, 220 key triples), not a sample.

| Control key | Source table.column | Matched / keys | Rate | Verdict |
| --- | --- | --- | --- | --- |
| `client_id` | `crb_we_di_dev.raw.client_party.party_id` | 43 / 43 | 100% | **use** |
| `client_id` | `crb_we_di_dev.published.loss_claims.client_party_id` | 43 / 43 | 100% | **use** (same id space as `party_id`) |
| `client_id` | `crb_we_di_dev.raw.client_party.global_party_id` | 40 / 43 | 93.0% | do not use |
| `client_id` | `crb_we_di_dev.raw.eclipse_loss.GlobalClientId` | 40 / 43 | 93.0% | do not use directly; map through `client_party` |
| `underwriting_year` | `year(crb_we_di_dev.published.claim_policy.policy_effective_date)` | 5 / 5 (and 220/220 triples below) | 100% | **use** (assumed definition) |
| `underwriting_year` | `year(crb_we_di_dev.raw.eclipse_loss.PolicyInception)` | 5 / 5 | 100% | alternative |
| `underwriting_year` | `year(crb_we_di_dev.raw.pas_policy.inception)` | 5 / 5 | 100% | alternative |
| `currency_code` | `crb_we_di_dev.published.loss_claims_financial_detail.currency_code` | 3 / 3 (and 220/220 triples) | 100% | **use** |
| `currency_code` | `crb_we_di_dev.raw.eclipse_loss.CurrencyCode` | 3 / 3 | 100% | alternative |
| `currency_code` | `crb_we_di_dev.raw.pas_policy.currency_code` | 1 / 3 | 33.3% | do not use (policy currency, not claim currency) |

| Key triple (client_id, underwriting_year, currency_code) | Matched / keys | Rate |
| --- | --- | --- |
| `eclipse_loss` (`GlobalClientId`, `year(PolicyInception)`, `CurrencyCode`) | 200 / 220 | 90.9% |
| `eclipse_loss` joined to `client_party` on `global_party_id = GlobalClientId`, key `party_id` | 220 / 220 | 100% |
| `loss_claims_financial_detail` (is_current) -> `loss_claims.client_party_id`, `year(claim_policy.policy_effective_date)`, `currency_code` | 220 / 220 (source also has exactly 220 keys) | 100% |

Findings:
* **Client id space.** The control uses `party_id` (= `loss_claims.client_party_id`). For 43 of 48 `client_party` rows `party_id = global_party_id`; for parties 1, 2, 3, 4 and 101 they differ (global 1001, 1002, 1003, 1004, 1001). `eclipse_loss.GlobalClientId` carries the global id, so control clients 1, 2, 4 do not match it directly and Eclipse ids 1001, 1002, 1004 have no control match.
* **Fan-out risk.** `global_party_id` 1001 maps to two parties (1 and 101). A join from `eclipse_loss` to `client_party` on `global_party_id` duplicates Client 1001's rows; the design needs a rule (party 101 does not appear in the control).
* **Underwriting year** is not a source column. `year(policy_effective_date)` reproduces every control key with the financial detail path; this is an assumption for Gate 1 to confirm.

## Reproduction check (informational, for the design)

Aggregating `crb_we_di_dev.published.loss_claims_financial_detail` where `is_current` (all rows `valued_as_of` 2026-12-20) by the mapped keys reproduces the control on all 220 keys within tolerance for `incurred` (`incurred_total`), `paid` (`paid_total`) and `outstanding` (`outstanding_total`), and the by-currency totals are equal. `crb_we_di_dev.raw.eclipse_loss` amounts (`TotalIncurred`, `PaidIndemnity`, `OutstandingClaim`) are far below the control (for example USD incurred about 107 thousand against 21.8 million) and do not reproduce it.

## SQL used

Control table `C` = `crb_we_marine_uat.dev_ethan_lee_marine_cargo_transform._control_client_incurred_claims`.

Profile:

```sql
SELECT count(*) rows, count(DISTINCT source_file) files, count(DISTINCT client_id) clients,
  count(DISTINCT struct(client_id, underwriting_year, currency_code)) dist_keys,
  sum(CASE WHEN client_id IS NULL THEN 1 ELSE 0 END) null_client,  -- same for each key and measure
  min(underwriting_year), max(underwriting_year),
  sum(incurred), sum(paid), sum(outstanding),
  sum(CASE WHEN abs(incurred - paid - outstanding) > 0.005 THEN 1 ELSE 0 END) identity_fail
FROM C;
-- by currency / year / client: GROUP BY currency_code | underwriting_year | client_id
SELECT count(*), count_if(parsed::string LIKE '%Valuation date: 2026-12-20%') FROM C_parsed;
```

Single-key match rate (pattern; repeated for each source column in the table above):

```sql
WITH k AS (SELECT DISTINCT client_id FROM C)
SELECT count(*) keys, count(s.id) matched
FROM k LEFT JOIN (SELECT DISTINCT CAST(party_id AS STRING) id FROM crb_we_di_dev.raw.client_party) s
  ON k.client_id = s.id;

WITH k AS (SELECT DISTINCT underwriting_year FROM C)
SELECT count(*) keys, count(s.y) matched
FROM k LEFT JOIN (SELECT DISTINCT CAST(year(PolicyInception) AS STRING) y FROM crb_we_di_dev.raw.eclipse_loss) s
  ON k.underwriting_year = s.y;

WITH k AS (SELECT DISTINCT currency_code FROM C)
SELECT count(*) keys, count(s.c) matched
FROM k LEFT JOIN (SELECT DISTINCT upper(trim(CurrencyCode)) c FROM crb_we_di_dev.raw.eclipse_loss) s
  ON k.currency_code = s.c;
```

Triple match through `client_party`:

```sql
WITH k AS (SELECT DISTINCT client_id, underwriting_year, currency_code FROM C),
s AS (SELECT DISTINCT CAST(cp.party_id AS STRING) id, CAST(year(e.PolicyInception) AS STRING) y, upper(trim(e.CurrencyCode)) c
      FROM crb_we_di_dev.raw.eclipse_loss e
      JOIN crb_we_di_dev.raw.client_party cp ON cp.global_party_id = e.GlobalClientId)
SELECT count(*) keys, count(s.id) matched
FROM k LEFT JOIN s ON k.client_id = s.id AND k.underwriting_year = s.y AND k.currency_code = s.c;
```

Triple match and reproduction through the financial detail:

```sql
WITH src AS (
  SELECT CAST(lc.client_party_id AS STRING) client_id, CAST(year(cp.policy_effective_date) AS STRING) underwriting_year,
         f.currency_code, sum(f.incurred_total) inc, sum(f.paid_total) paid, sum(f.outstanding_total) os
  FROM crb_we_di_dev.published.loss_claims_financial_detail f
  JOIN crb_we_di_dev.published.loss_claims lc ON lc.claim_id = f.claim_id
  JOIN crb_we_di_dev.published.claim_policy cp ON cp.claim_policy_id = lc.claim_policy_id
  WHERE f.is_current
  GROUP BY 1, 2, 3)
SELECT count(*) ctl_keys, count(s.client_id) matched,
  count_if(abs(c.incurred - s.inc) <= greatest(1.0, 0.001 * abs(c.incurred))) inc_within_tol,
  count_if(abs(c.paid - s.paid) <= greatest(1.0, 0.001 * abs(c.paid))) paid_within_tol,
  count_if(abs(c.outstanding - s.os) <= greatest(1.0, 0.001 * abs(c.outstanding))) os_within_tol
FROM C c LEFT JOIN src s
  ON c.client_id = s.client_id AND c.underwriting_year = s.underwriting_year AND c.currency_code = s.currency_code;
-- result: 220 keys, 220 matched, 220/220/220 within tolerance
```

## Data gaps for Gate 1

* None on the control itself (all keys and measures present, extraction pass).
* Design decisions to confirm: underwriting year = `year(claim_policy.policy_effective_date)`; client id = `party_id` (not the Eclipse global id); handling of `global_party_id` 1001 mapping to two parties.
