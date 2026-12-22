---
term: Reserve
synonyms: [provision, outstanding, case reserve]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Incurred Loss, Claim]
sources: [CRB glossary (client-owned; copied into the SDK 2026-12-22), 'https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf']
---
## Definition

A reserve (also referred to as a provision) is the insurer's estimated financial amount set aside to cover the expected future cost of a claim or claim section, representing the outstanding liability not yet paid.

## Business context

Case reserves on open cargo claims are part of incurred loss; statutory incurred also includes IBNR, which these sources do not carry ([NAIC Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf)).

## Data usage

Source tables: raw.eclipse_loss (OutstandingClaim, OutStandingFees), transform.int__eclipse_participations_rebuilt (outstanding_claim, outstanding_fees), published.loss_claims_financial_detail (outstanding_*), published.claims_stats_claim_lines (outstanding).
