---
term: Paid Loss
synonyms: [paid claims]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Incurred Loss, Movement]
sources: ['https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf']
---
## Definition

Paid loss is the amount actually paid on claims to the valuation date, including or excluding fees as stated.

## Business context

Paid loss plus outstanding gives incurred ([NAIC Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf)).

## Data usage

Source tables: raw.eclipse_loss (PaidIndemnity, PaidFees), transform.int__eclipse_participations_rebuilt (paid_indemnity, paid_fees), published.loss_claims_financial_detail (paid_*), published.claims_stats_policy_summary (paid_usd).
