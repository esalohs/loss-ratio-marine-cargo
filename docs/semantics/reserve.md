---
term: Reserve
synonyms: [provision, Outstanding, Case Reserve]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Incurred Losses, IBNR]
sources: [CRB glossary (client-owned; copied into the SDK 2026-12-22), 'https://www.irmi.com/term/insurance-definitions/incurred-but-not-reported']
---
## Definition

A reserve (also referred to as a provision) is the insurer's estimated financial amount set aside to cover the expected future cost of a claim or claim section, representing the outstanding liability not yet paid.

## Business context

Outstanding case reserves are part of incurred losses. IBNR is not a case reserve and is excluded.

## Data usage

Source tables: raw.eclipse_loss (OutstandingClaim, OutStandingFees), published.loss_claims_financial_detail (outstanding_claim, outstanding_total)
