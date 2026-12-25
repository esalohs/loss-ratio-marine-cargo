# Session 21: Reconciliation control profiling — wave d1 (run 909590391155733)

## Summary

One control declared (`client_incurred_claims`, authoritative, PDF origin). I profiled its table `crb_we_marine_uat.dev_ethan_lee_marine_cargo_transform._control_client_incurred_claims`: 43 statements, 220 rows, keys unique and non-null, all declared keys and measures present, `incurred = paid + outstanding` on every row. All 43 statements show valuation date 2026-12-20, which equals the declared as_of. Extraction (wave d0) status pass, so no extraction data gap.

## Key mapping findings

* `client_id` = `client_party.party_id` = `loss_claims.client_party_id` (100%). `eclipse_loss.GlobalClientId` carries the global id (93%: parties 1, 2, 4 have global ids 1001, 1002, 1004).
* `global_party_id` 1001 maps to two parties (1 and 101): a join on it fans out.
* `underwriting_year` is not a source column; `year(claim_policy.policy_effective_date)` (or `year(PolicyInception)`) matches all 5 years. This is an assumption for Gate 1.
* `currency_code` = `loss_claims_financial_detail.currency_code` / `eclipse_loss.CurrencyCode` (100%); `pas_policy.currency_code` only 33%.
* Aggregating `loss_claims_financial_detail` (is_current) by the mapped keys reproduces all 220 control rows exactly (EXCEPT both ways = 0). `eclipse_loss` raw amounts do not reproduce the control.

## Changes

### Files
* `docs/reconciliation/controls/client_incurred_claims.md` — created (profile, mappings, SQL)
* `docs/reconciliation/controls/README.md` — created (control list with authority and tolerance)

### Assets
None (read-only SQL on serverless).

## Checks

| Check | Result |
| --- | --- |
| Branch `genie-build-development-v4` (repo API, read-only) | pass |
| One profile per declared control | pass (1/1) |
| Each declared key and measure exists | pass (3 keys, 3 measures) |
| Each key mapping has a match rate and SQL | pass |
| No row-level client values beyond totals and counts | pass (totals by currency, year and client only) |
| Independent check: EXCEPT control vs financial-detail aggregate | pass (0 / 0) |

## Notes for later sessions

* Session 22 (join proofs): prove `eclipse_loss.GlobalClientId -> client_party.global_party_id` cardinality (1001 is one-to-two).
* Session 23 (design): the financial detail path is the candidate rule that reproduces the control; confirm the underwriting-year definition at Gate 1.

## Requests

None.
