---
term: Claim Status
synonyms: [Status]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Claim, Reserve]
sources: ['https://www.lloyds.com/help/glossary-and-acronyms']
---
## Definition

Whether a claim is still open (reserves may change) or closed.

## Business context

Open claims carry outstanding reserves; closed claims should carry none.

## Data usage

Source tables: raw.eclipse_loss (ClaimStatus), published.loss_claims (claim_status_code), published.claims_stats_claim_lines (claim_status)

## Values from EDA

values_from_eda: true

* raw.eclipse_loss.ClaimStatus: `Closed` (4487 rows), `Open` (66 rows).
