---
term: Earned Premium
synonyms: [EP, Earned]
domain: marine_cargo_loss_ratio
subdomain: underwriting
related_terms: [Gross Written Premium, Deposit Premium, Open Cover, Single Voyage Policy]
sources: ['https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf#page=7', 'https://www.actuaries.org.uk/system/files/documents/pdf/0467-0530.pdf#page=12', 'https://content.naic.org/sites/default/files/pfr-24.pdf#page=18']
---
## Definition

The portion of written premium that corresponds to the cover already provided up to the valuation date.

## Business context

The denominator of the loss ratio. Annual hull and liability policies earn pro rata by day; single-voyage cargo earns over the voyage dates; open covers earn from declarations, not from the deposit premium. Converted to USD at one fixed rate per currency.

## Data usage

Source tables: raw.pas_policy (gross_premium, hereto_share_pct, inception, expiration, currency_code), raw.fx_rates
Proxy: pro rata over the policy period for all policies, because no voyage dates or declarations are available.
