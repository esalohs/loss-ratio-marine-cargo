---
term: Incurred Losses
synonyms: [Gross Incurred Loss, Incurred Claims, Incurred]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Paid Losses, Reserve, Allocated Claims Expenses, Recoveries, IBNR]
sources: ['https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf#page=7', 'https://www.irmi.com/term/insurance-definitions/incurred-loss-ratio']
---
## Definition

Paid losses plus outstanding case reserves plus allocated claims expenses, less salvage and subrogation received. IBNR is excluded.

## Business context

The numerator of the gross incurred loss ratio. Industry definitions can also include IBNR and unallocated expenses; this domain excludes both per the owner's rules.

## Data usage

Source tables: raw.eclipse_loss (PaidIndemnity, OutstandingClaim, PaidFees, OutStandingFees, RecoverySalvage, RecoverySubrogation), published.loss_claims_financial_detail, raw.fx_rates
Converted to USD at one fixed rate per currency, then summed to policy level.
