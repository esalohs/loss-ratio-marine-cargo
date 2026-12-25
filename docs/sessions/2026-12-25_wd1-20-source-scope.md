# Session 20 (wave d1): Source inventory and scope proposal

Run 909590391155733, 2026-12-25. Mode edit, read-only SQL on serverless. Branch checked (Git folder on `genie-build-development-v4`). No Git commands.

## What was done
* Profiled all 15 tables in `docs/inputs_report.md` (system "Claims and policy sources": crb_we_di_dev.raw / .transform / .published). Columns and comments came from information_schema. Rows came from COUNT(*). Single-column and composite keys came from COUNT(DISTINCT) = COUNT(*) with no nulls. Date ranges came from MIN/MAX. Category distributions were read only for non-sensitive columns (class of business, risk code, currency, rate type, participation type).
* Wrote `docs/scope/proposed_scope.md`: 6 tables include (raw.pas_policy, published.claim_policy, published.loss_claims, published.loss_claims_financial_detail, raw.client_party, raw.fx_rates) and 9 exclude (report-shaped published tables, pipeline evidence tables, and raw/staged/intermediate Eclipse layers duplicated by the published layer). There is also a profile details table and 6 open questions.
* `reviews/decisions.yaml` does not exist, so no pinned `source_table_scope` applies.

## Key findings (for Gate 1 and sessions 04/22/23)
* Only one class of business is in the data (Marine Cargo, risk code V, PAS `CARGO INTERNATIONAL`). There is no hull and machinery or marine liability data, but the request asks for both.
* No earned premium exists, only PAS `gross_premium` (USD, written).
* All recoveries are 0 in raw Eclipse and in the published financial detail.
* Claims are in USD/GBP/EUR and premium is in USD, so FX (`raw.fx_rates`, 4 rate types) is needed for totals.
* Staging removes 82 short-form duplicate rows (raw 4553 vs staged 4471).

## Checks
* Every inputs_report table appears exactly once with include/exclude and a reason: pass (a parse of the written file found 15 rows, and the set equals the 15 inputs_report tables).
* Row counts and keys come from queries run in this session: pass.
* No row-level values from sensitive columns: pass.

## Requests
None.
