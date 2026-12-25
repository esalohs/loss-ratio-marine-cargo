---
term: Reporting Currency
synonyms: [USD, Base Currency]
domain: marine_cargo_loss_ratio
subdomain: underwriting
related_terms: [Earned Premium, Incurred Losses]
sources: ['https://iumi.com/wp-content/uploads/2025/03/Scope-of-marine-premium-and-loss-ratio-reporting.pdf#page=1']
---
## Definition

The currency all amounts are converted to for reporting: USD, using one fixed rate per currency.

## Business context

Applied to both premium and claims so that totals across currencies are comparable.

## Data usage

Source tables: raw.fx_rates (currency_code, rate_type, effective_date, rate_to_usd)
Which rate_type is the fixed rate is an owner question.

## Values from EDA

values_from_eda: true

* raw.fx_rates.rate_type: `ECLIPSE`, `CLOSE`, `CRRNT`, `AVG` (7578 rows each).
* raw.pas_policy.currency_code: `USD` (219 rows).
