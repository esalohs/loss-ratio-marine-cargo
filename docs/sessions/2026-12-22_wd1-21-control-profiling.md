# Session 21 — Reconciliation control profiling (wave d1)

* **Status:** pass
* **Date:** 2026-12-22
* **Run:** 38903460339659
* **Mode:** edit (allow_execute), read-only SQL on warehouse `9b2a4bf687b0b607`. No Git commands; branch `genie-build-development` checked from `.git/HEAD`.

## What was done

One declared control, `client_incurred_claims` (pdf origin, authoritative). Profiled the d0 control table `crb_we_marine_uat.dev_ethan_lee_transform_v2._control_client_incurred_claims`, citing the extraction report (pass, 43/43 statements).

* Shape: 43 files, 220 rows, 43 clients, UW years 2021-2025, currencies EUR/GBP/USD. Declared key (client_id, underwriting_year, currency_code) is unique (220 distinct), no nulls in keys or measures, `incurred = paid + outstanding` on every row, no negatives.
* Totals by currency, by UW year and by client written to the profile. UW 2021 is about 85% of incurred, about 97% of that from client 1.
* Key mapping: control `client_id` = `raw.client_party.party_id` (43/43) and `published.loss_claims.client_party_id` (43/43); Eclipse `GlobalClientId` matches 40/43 (misses 1, 2, 4, which are local ids mapped to global 1001/1002/1004 in `client_party`). Underwriting year has no stored column; `year(eclipse_loss.PolicyInception)`. Full composite key through the party mapping: 220/220; without the mapping 200/220.

## Findings for Gate 1 (session 23)

1. Client grain: local parties 1 and 101 share global id 1001; 101 is not in the control. Decide `party_id` vs `global_party_id` grain.
2. Underwriting year is derived from policy inception year (no source column).
3. as_of (2026-12-20) cannot be verified: statement valuation date is not extracted.
4. Large 2021 concentration on client 1: check for a single large loss / general average claim.

## Files modified

* `docs/reconciliation/controls/client_incurred_claims.md` — created
* `docs/reconciliation/controls/README.md` — created

## Assets modified

None.

## Checks

| Check | Result |
| --- | --- |
| One profile per declared control | pass (1/1) |
| Each declared key and measure exists | pass (3 keys, 3 measures) |
| Each key mapping has a match rate and SQL | pass |
| No row-level client values beyond totals and counts | pass (only aggregates; client names not read) |
| Derived totals re-checked with a separate query | pass |

## Requests

None.
