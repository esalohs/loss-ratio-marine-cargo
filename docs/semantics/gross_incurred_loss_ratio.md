---
term: Gross Incurred Loss Ratio
synonyms: [Loss Ratio, Incurred Loss Ratio, LR]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Incurred Losses, Earned Premium, Underwriting Year, Paid Loss Ratio]
sources: ['https://www.irmi.com/term/insurance-definitions/incurred-loss-ratio', 'https://content.naic.org/glossary-insurance-terms', 'https://www.lloyds.com/market-resources/requirements-and-standards/lloyds-requirements-of-the-council/operating-at-lloyds/syndicate-accounting/underwriting-year-accounts']
---
## Definition

Gross incurred losses for a set of policies divided by the earned premium of the same policies, gross of outward reinsurance and before brokerage, on an underwriting-year basis. Industry sources define the incurred loss ratio as losses paid and reserved divided by premiums earned.

## Business context

The headline KPI of this domain, reported by underwriting year and class of business with year and portfolio totals. Totals are computed as sum of incurred losses over sum of earned premium, never as an average of ratios. The ratio is null where earned premium is zero or negative. Recent underwriting years are immature and are flagged.

## Data usage

Source tables: raw.eclipse_loss, published.loss_claims_financial_detail, raw.pas_policy, raw.fx_rates, published.claim_policy
Proxy: earned premium is pro rata over the policy period for all classes, because no voyage dates or open-cover declarations exist in the source metadata.
Numerator and denominator are aggregated to policy level before joining; policies without claims are kept.
