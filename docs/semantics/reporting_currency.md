---
term: Reporting Currency
synonyms: [USD, original currency]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Loss Ratio]
sources: ['https://www.lloyds.com/help/glossary-and-acronyms']
---
## Definition

Reporting currency is the single currency (here USD) into which original-currency amounts are converted for aggregation.

## Business context

The request asks for both original currency and USD; summing mixed currencies is a known precedent failure (see 06_precedents.md).

## Data usage

Source tables: raw.fx_rates (currency_code, rate_type, effective_date, rate_to_usd), raw.eclipse_loss (CurrencyCode), raw.pas_policy (currency_code), published.claims_stats_policy_summary (fx_rate_type).

## Values from EDA

values_from_eda: true

Code values for `rate_type` (raw.fx_rates) and `fx_rate_type` (published.claims_stats_policy_summary) are not documented in the metadata. Deep EDA lists the observed values; their meanings are not guessed here.
