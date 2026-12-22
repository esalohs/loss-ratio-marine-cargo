# Reconciliation controls

Controls declared in `project.yaml` (via `docs/plans/de_sources.json`), profiled by session 21 (wave d1) on 2026-12-22.

| Control | Profile | Origin | Authority | Keys | Measures | Currency | as_of | Tolerance |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| client_incurred_claims | [client_incurred_claims.md](client_incurred_claims.md) | pdf ([extraction](client_incurred_claims_extraction.md), pass) | authoritative | client_id, underwriting_year, currency_code | incurred, paid, outstanding | native | 2026-12-20 | relative 0.001, absolute 1.0 |

Gate 1 items raised by the profiles:

* client_incurred_claims: control `client_id` is the local `client_party.party_id`; Eclipse uses the global id. Local parties 1 and 101 share one global id; confirm whether control client 1 includes party 101.
* client_incurred_claims: no source column stores underwriting year; it is derived from policy inception year (full-key match 220/220 with that rule).
* client_incurred_claims: the statements' valuation date is not extracted, so as_of cannot be verified from the data.
