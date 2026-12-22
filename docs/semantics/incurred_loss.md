---
term: Incurred Loss
synonyms: [incurred claims, incurred]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Paid Loss, Reserve, Loss Ratio]
sources: ['https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf']
---
## Definition

Incurred loss is paid loss plus outstanding case reserves as at a valuation date; statutory definitions also add IBNR ([NAIC Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf)).

## Business context

No IBNR appears in the sources, so incurred here is paid plus case reserve (see the ibnr_excluded precedent).

## Data usage

Source tables: raw.eclipse_loss (TotalIncurred), published.loss_claims_financial_detail (incurred_claim, incurred_expense, incurred_medical, incurred_total), published.claims_stats_policy_summary (incurred_usd).
Proxy: excludes IBNR.
