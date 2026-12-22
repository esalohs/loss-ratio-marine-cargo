---
term: Loss
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Claim, Incurred Loss, General Average, Particular Average]
sources: [CRB glossary (client-owned; copied into the SDK 2026-12-22), 'https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf']
---
## Definition

A loss is the financial or operational impact suffered by the insured due to an incident. It may occur with or without physical damage (e.g., business interruption or loss of access).

## Business context

Cargo losses range from partial damage (particular average) to total loss of a shipment, plus the insured's share of general average contributions and salvage charges ([IUMI Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf)).

## Data usage

Source tables: raw.eclipse_loss (LossId, LossKey, IncidentDate), published.loss_claims (loss_id, accident_date, cause_of_loss_code).

## Values from EDA

values_from_eda: true

Code values for `cause_of_loss_code` (published.loss_claims) are not documented in the metadata. Deep EDA lists the observed values; their meanings are not guessed here.
