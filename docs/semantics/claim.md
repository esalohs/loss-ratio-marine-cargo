---
term: Claim
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Loss, Reserve, Claim Count, Conveyance]
sources: [CRB glossary (client-owned; copied into the SDK 2026-12-22), 'https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf']
---
## Definition

A claim is a formal request for compensation or service under an insurance policy. It arises when the insured or claimant believes a covered loss has occurred.

## Business context

In marine cargo a claim is usually made by the cargo owner or consignee for loss of or damage to goods in transit or in storage, and is assessed against the per-conveyance limit of the open cover ([IUMI Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf)).

## Data usage

Source tables: raw.eclipse_loss, transform.stg__eclipse_loss, transform.int__eclipse_claims_rebuilt, published.loss_claims. Keys: BrokerClaimNumber / broker_claim_number, CarrierClaimNumber / carrier_claim_number, claim_id. Status: ClaimStatus, claim_status_code (coded).

## Values from EDA

values_from_eda: true

Code values for `ClaimStatus`, `ClaimType` (raw.eclipse_loss) and `claim_status_code`, `claim_scope_code` (published.loss_claims) are not documented in the metadata. Deep EDA lists the observed values; their meanings are not guessed here.
