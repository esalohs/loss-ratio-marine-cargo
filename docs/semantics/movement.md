---
term: Movement
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Claim, Paid Losses]
sources: [CRB glossary (client-owned; copied into the SDK 2026-12-22), 'https://iumi.com/wp-content/uploads/2025/03/Scope-of-marine-premium-and-loss-ratio-reporting.pdf#page=1']
---
## Definition

A movement is a granular financial transaction recorded as part of the settlement process, representing an individual payment, reserve change, or adjustment made toward compensating a specific claim section.

## Business context

Movements are summed to claim and then policy level to give paid, outstanding and fees.

## Data usage

Source tables: raw.eclipse_loss (MovementDate), transform.int__eclipse_participations_rebuilt (movement_id, movement_date)
