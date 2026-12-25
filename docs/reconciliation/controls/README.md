# Reconciliation controls — loss_ratio_marine_cargo

Controls declared in `project.yaml` (via `docs/plans/de_sources.json` `controls`). Profiled by session 21 (wave d1, run 909590391155733, 2026-12-25).

| Control | Profile | Authority | Tolerance | Origin | Currency | as_of | Rows | Extraction |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| client_incurred_claims | [client_incurred_claims.md](client_incurred_claims.md) | authoritative | relative 0.001, absolute 1.0 | pdf (43 statements) | native | 2026-12-20 | 220 | [pass](client_incurred_claims_extraction.md) |

Keys: `client_id`, `underwriting_year`, `currency_code`. Measures: `incurred`, `paid`, `outstanding`. All present; key mapping match rate 100% on all 220 key triples via `loss_claims_financial_detail` (is_current) -> `loss_claims.client_party_id` and `year(claim_policy.policy_effective_date)`.
