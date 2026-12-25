---
term: Claim
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Claim Count, Claim Status, Incurred Losses]
sources: [CRB glossary (client-owned; copied into the SDK 2026-12-22), 'https://www.irmi.com/term/insurance-definitions/incurred-loss-ratio']
---
## Definition

A claim is a formal request for compensation or service under an insurance policy. It arises when the insured or claimant believes a covered loss has occurred.

## Business context

Claims are the unit of loss in this domain; their movements give paid, outstanding, fees and recoveries.

## Data usage

Source tables: raw.eclipse_loss, transform.stg__eclipse_loss, published.loss_claims, published.claims_stats_claim_lines
