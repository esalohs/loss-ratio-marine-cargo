---
term: Allocated Claims Expenses
synonyms: [ALAE, Claims Fees, Fees]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Incurred Losses]
sources: ['https://www.irmi.com/term/insurance-definitions/allocated-loss-adjustment-expense']
---
## Definition

Loss adjustment expenses assignable to specific claims (ALAE), such as surveyor, adjuster and legal fees on a claim. Expenses not allocated to a claim (ULAE) are not included.

## Business context

Included in incurred losses per the owner's rules.

## Data usage

Source tables: raw.eclipse_loss (PaidFees, OutStandingFees), published.loss_claims_financial_detail (paid_expense, outstanding_expense)
Proxy: fee columns are taken as allocated claims expenses; owner to confirm.
