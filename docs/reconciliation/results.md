# Reconciliation results: loss_ratio_marine_cargo

Session 26 (wave d7), build run 162490894450534, 2026-12-25. Read-only SQL. Development data: these numbers are build checks, not client results.

Published schema: `crb_we_marine_uat.dev_ethan_lee_marine_cargo_published`, written by pipeline update `918c1a8e-1742-44de-9236-d88d39e36a70` (session 25).

## Summary

| Control | Authority | Tolerance | Control keys | Published keys | Matched (all measures in tolerance) | Mismatched incurred | Mismatched paid | Mismatched outstanding | Missing in published | Missing in control | Result |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| client_incurred_claims | authoritative | relative 0.001, absolute 1.0 (larger applies) | 220 | 220 | 220 | 0 | 0 | 0 | 0 | 0 | **within tolerance** |

Largest absolute difference on any key: incurred 0.00, paid 0.00, outstanding 0.00. Details per control: [mismatches/client_incurred_claims.md](mismatches/client_incurred_claims.md).

## client_incurred_claims

* Control table `crb_we_marine_uat.dev_ethan_lee_marine_cargo_transform._control_client_incurred_claims` (43 PDF statements, extraction pass). Keys `client_id`, `underwriting_year`, `currency_code`; measures `incurred`, `paid`, `outstanding`; currency native; as_of 2026-12-20.
* Published side: `claim_financials` grouped by `cast(client_party_id as string)`, `cast(underwriting_year as string)`, `currency_code`, native `incurred`, `paid`, `outstanding` (the design rule for this control).
* Timing: all 447 `claim_financials` rows have `valued_as_of` = 2026-12-20, equal to the control as_of. 0 rows with a null key.

### Totals by currency (native)

| Currency | Control rows | Control incurred | Published incurred | Control paid | Published paid | Control outstanding | Published outstanding | Published rows | Published recoveries |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| EUR | 63 | 1,225,526.00 | 1,225,526.00 | 1,225,526.00 | 1,225,526.00 | 0.00 | 0.00 | 126 | 0.00 |
| GBP | 77 | 1,683,995.00 | 1,683,995.00 | 1,663,995.00 | 1,663,995.00 | 20,000.00 | 20,000.00 | 154 | 0.00 |
| USD | 80 | 21,759,473.00 | 21,759,473.00 | 21,709,473.00 | 21,709,473.00 | 50,000.00 | 50,000.00 | 167 | 0.00 |

### Cross-check

The same comparison done a second way (pandas outer merge of the control against `transform.t_claim_financial` summed by the three keys): 220 keys on both sides, 0 only in the control, 0 only in the transform table, largest difference 0.0 on each measure.

### SQL

```sql
WITH c AS (SELECT client_id, underwriting_year, currency_code, incurred, paid, outstanding
  FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_transform._control_client_incurred_claims),
s AS (SELECT CAST(client_party_id AS STRING) client_id, CAST(underwriting_year AS STRING) underwriting_year, currency_code,
  sum(incurred) incurred, sum(paid) paid, sum(outstanding) outstanding
  FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials GROUP BY 1, 2, 3),
j AS (SELECT c.incurred ci, s.incurred si, c.paid cp, s.paid sp, c.outstanding co, s.outstanding so,
  c.client_id IS NOT NULL in_c, s.client_id IS NOT NULL in_s
  FROM c FULL OUTER JOIN s
    ON c.client_id = s.client_id AND c.underwriting_year = s.underwriting_year AND c.currency_code = s.currency_code),
k AS (SELECT *,
  abs(ci - si) <= greatest(1.0, 0.001 * abs(ci)) ok_i,
  abs(cp - sp) <= greatest(1.0, 0.001 * abs(cp)) ok_p,
  abs(co - so) <= greatest(1.0, 0.001 * abs(co)) ok_o FROM j)
SELECT count_if(in_c) ctl_keys, count_if(in_s) src_keys,
  count_if(in_c AND in_s AND ok_i AND ok_p AND ok_o) matched,
  count_if(in_c AND in_s AND NOT ok_i) mm_incurred,
  count_if(in_c AND in_s AND NOT ok_p) mm_paid,
  count_if(in_c AND in_s AND NOT ok_o) mm_outstanding,
  count_if(in_c AND NOT in_s) missing_in_published,
  count_if(in_s AND NOT in_c) missing_in_control,
  max(abs(ci - si)), max(abs(cp - sp)), max(abs(co - so))
FROM k;
-- 220, 220, 220, 0, 0, 0, 0, 0, 0.00, 0.00, 0.00

-- totals by currency
WITH c AS (SELECT currency_code, sum(incurred) ci, sum(paid) cp, sum(outstanding) co, count(*) n
  FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_transform._control_client_incurred_claims GROUP BY 1),
s AS (SELECT currency_code, sum(incurred) si, sum(paid) sp, sum(outstanding) so, sum(recoveries) sr, count(*) rows
  FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials GROUP BY 1)
SELECT * FROM c FULL JOIN s USING (currency_code) ORDER BY 1;

-- timing and null keys
SELECT valued_as_of, count(*),
  count_if(client_party_id IS NULL OR currency_code IS NULL OR underwriting_year IS NULL) null_keys
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials GROUP BY 1;
-- 2026-12-20, 447, 0
```

## Rejected and excluded rows

* `excluded_records` (published): 0 rows (counted in this session).
* Quarantine tables and expectation counts: 0 failed and 0 dropped records on all 22 expectations, as reported by session 25 in `data-pipelines/RUN_NOTES.md` (not re-counted here). The design expects 0 on each, so no rejections are above the design's expectation.
