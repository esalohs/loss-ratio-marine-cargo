# Mismatches: client_incurred_claims

Session 26 (wave d7), build run 162490894450534, 2026-12-25. Authoritative control, PDF origin (43 statements, extraction pass in [../controls/client_incurred_claims_extraction.md](../controls/client_incurred_claims_extraction.md)).

## Mismatch groups

None. All 220 control keys (`client_id`, `underwriting_year`, `currency_code`) are in `claim_financials` and match on incurred, paid and outstanding within tolerance (relative 0.001, absolute 1.0); the largest difference on any key is 0.00. No published key is missing from the control.

| Group | Keys | Cause | Rows involved | Statements (source_file, page) |
| --- | --- | --- | --- | --- |
| (none) | 0 | - | - | - |

## Causes checked

* Quarantined rows: 0 failed / 0 dropped on every expectation (session 25 `data-pipelines/RUN_NOTES.md`); `excluded_records` 0 rows.
* Unmatched joins: 0 keys missing on either side.
* Currency: compared in native currency, the control's basis; totals equal per currency (EUR, GBP, USD).
* Timing: every `claim_financials` row is valued 2026-12-20, the control as_of.
* Extraction: 43/43 statements parsed, no statement failed or left out.

The SQL is in [../results.md](../results.md).
