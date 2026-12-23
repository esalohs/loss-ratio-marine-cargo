# Reconciliation results (session 26, wave d7)

Run 221044510330591, 2026-12-23. Read-only SQL on serverless against the tables written by pipeline update `603c2cdf-3d18-4f73-a80c-bf389742d660` (session 25). These may be development data: the numbers are build checks, not client results.

Match rule: a key matches when every measure is within the control's tolerance, `abs(control - published) <= greatest(absolute, relative * abs(control))`, compared in the control's currency. The rule was tested on known cases first (100 vs 102: mismatch; 100 vs 100.5: match; 10,000 vs 10,009: match; 10,000 vs 10,011: mismatch).

## Summary

| Control | Authority | Published table | Keys | Matched | Mismatched (incurred / paid / outstanding) | Only in control | Only in published | Result |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| client_incurred_claims | authoritative | `crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss_by_client_year_currency` | 220 | 220 | 0 / 0 / 0 | 0 | 0 | **reconciled** |

## client_incurred_claims

* Control table: `crb_we_marine_uat.dev_ethan_lee_transform_v2._control_client_incurred_claims` (220 rows from 43 PDF statements; extraction status pass, 0 failed statements).
* Keys: `client_id` (local party id), `underwriting_year` (cast to integer), `currency_code`. Measures: `incurred`, `paid`, `outstanding`. Currency: native. Tolerance: relative 0.001, absolute 1.0.
* Result: 220 keys after a full outer join; 220 on both sides, 220 within tolerance on all three measures, 0 mismatched, 0 missing on either side. Every key is exact (largest absolute difference 0.00).
* Mismatch groups: none (see [mismatches/client_incurred_claims.md](mismatches/client_incurred_claims.md)).

### Totals (native currency; the overall line is a mixed-currency checksum only)

| Currency | Keys | Control incurred | Published incurred | Control paid | Published paid | Control outstanding | Published outstanding |
| --- | --- | --- | --- | --- | --- | --- | --- |
| EUR | 63 | 1,225,526 | 1,225,526.00 | 1,225,526 | 1,225,526.00 | 0 | 0.00 |
| GBP | 77 | 1,683,995 | 1,683,995.00 | 1,663,995 | 1,663,995.00 | 20,000 | 20,000.00 |
| USD | 80 | 21,759,473 | 21,759,473.00 | 21,709,473 | 21,709,473.00 | 50,000 | 50,000.00 |
| All (checksum) | 220 | 24,668,994 | 24,668,994.00 | 24,598,994 | 24,598,994.00 | 70,000 | 70,000.00 |

By underwriting year the published table gives 2021 20,973,490; 2022 662,563; 2023 979,397; 2024 1,265,432 (outstanding 70,000); 2025 788,112 incurred, the same as the control profile.

### Cross-check (independent path)

`published.claim_loss` (claim x currency x interest, built from the interest layer rather than the financial detail) summed to the control grain also gives 220 keys, 0 only on either side, 220 within tolerance. Its currency totals equal the table above.

### Rejected rows

All six quarantine tables are empty and every expectation failed and dropped 0 rows (data-pipelines/RUN_NOTES.md), the same as the design's expectation of 0. No row was held back from the reconciled table.

### as_of

The control's declared as_of is 2026-12-20 and the claim financials are valued as of 2026-12-20 (design). The statements carry no valuation date, so this cannot be checked from the control itself; it does not cause a difference today.

### SQL

```sql
WITH c AS (
  SELECT client_id, CAST(underwriting_year AS INT) AS underwriting_year, currency_code,
         incurred, paid, outstanding, source_file, page
  FROM crb_we_marine_uat.dev_ethan_lee_transform_v2._control_client_incurred_claims),
p AS (
  SELECT client_id, underwriting_year, currency_code, incurred, paid, outstanding
  FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss_by_client_year_currency),
j AS (
  SELECT coalesce(c.client_id, p.client_id) client_id,
         coalesce(c.underwriting_year, p.underwriting_year) underwriting_year,
         coalesce(c.currency_code, p.currency_code) currency_code,
         c.incurred c_inc, p.incurred p_inc, c.paid c_paid, p.paid p_paid,
         c.outstanding c_os, p.outstanding p_os,
         c.client_id IS NOT NULL in_c, p.client_id IS NOT NULL in_p
  FROM c FULL OUTER JOIN p
    ON c.client_id = p.client_id AND c.underwriting_year = p.underwriting_year AND c.currency_code = p.currency_code),
t AS (
  SELECT *,
    abs(c_inc - p_inc)   <= greatest(1.0, 0.001 * abs(c_inc))  ok_inc,
    abs(c_paid - p_paid) <= greatest(1.0, 0.001 * abs(c_paid)) ok_paid,
    abs(c_os - p_os)     <= greatest(1.0, 0.001 * abs(c_os))   ok_os
  FROM j)
SELECT count(*) keys,
  sum(CASE WHEN in_c AND in_p THEN 1 ELSE 0 END) both_sides,
  sum(CASE WHEN in_c AND NOT in_p THEN 1 ELSE 0 END) only_control,
  sum(CASE WHEN in_p AND NOT in_c THEN 1 ELSE 0 END) only_published,
  sum(CASE WHEN in_c AND in_p AND ok_inc AND ok_paid AND ok_os THEN 1 ELSE 0 END) matched,
  sum(CASE WHEN in_c AND in_p AND NOT ok_inc THEN 1 ELSE 0 END) mism_incurred,
  sum(CASE WHEN in_c AND in_p AND NOT ok_paid THEN 1 ELSE 0 END) mism_paid,
  sum(CASE WHEN in_c AND in_p AND NOT ok_os THEN 1 ELSE 0 END) mism_outstanding,
  max(abs(c_inc - p_inc)) max_abs_diff_inc,
  sum(c_inc), sum(p_inc), sum(c_paid), sum(p_paid), sum(c_os), sum(p_os)
FROM t;
```

Totals by currency (repeat with `underwriting_year`):

```sql
SELECT currency_code, count(*), sum(incurred), sum(paid), sum(outstanding)
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss_by_client_year_currency
GROUP BY currency_code;
```

Cross-check through `claim_loss`:

```sql
WITH c AS (SELECT client_id, CAST(underwriting_year AS INT) uw, currency_code ccy, incurred, paid, outstanding
           FROM crb_we_marine_uat.dev_ethan_lee_transform_v2._control_client_incurred_claims),
p AS (SELECT CAST(client_party_id AS STRING) client_id, underwriting_year uw, currency_code ccy,
             sum(incurred_gross) incurred, sum(paid) paid, sum(outstanding) outstanding
      FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss GROUP BY ALL)
SELECT count(*) keys,
  sum(CASE WHEN c.client_id IS NULL THEN 1 ELSE 0 END) only_claim_loss,
  sum(CASE WHEN p.client_id IS NULL THEN 1 ELSE 0 END) only_control,
  sum(CASE WHEN abs(c.incurred - p.incurred) <= greatest(1.0, 0.001 * abs(c.incurred))
            AND abs(c.paid - p.paid) <= greatest(1.0, 0.001 * abs(c.paid))
            AND abs(c.outstanding - p.outstanding) <= greatest(1.0, 0.001 * abs(c.outstanding)) THEN 1 ELSE 0 END) matched
FROM c FULL OUTER JOIN p USING (client_id, uw, ccy);
```
