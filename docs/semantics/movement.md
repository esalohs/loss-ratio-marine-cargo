---
term: Movement
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Paid Loss, Reserve, Settlement]
sources: [CRB glossary (client-owned; copied into the SDK 2026-12-22), 'https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf']
---
## Definition

A movement is a granular financial transaction recorded as part of the settlement process, representing an individual payment, reserve change, or adjustment made toward compensating a specific claim section.

## Business context

Each payment or reserve change on a cargo claim is a movement; cumulative movements to the valuation date give paid and outstanding amounts as at that date.

## Data usage

Source tables: raw.eclipse_loss (MovementDate), transform.int__eclipse_participations_rebuilt (movement_id, movement_date), published.loss_claims_financial_detail (claim_movement_settlement_id, valued_as_of).
