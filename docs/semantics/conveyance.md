---
term: Conveyance
synonyms: [per conveyance, vessel]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Per-Conveyance Limit, Claim]
sources: ['https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf']
---
## Definition

A conveyance is the vessel, aircraft, vehicle or storage location carrying the goods; the cargo policy limit applies per conveyance or location ([IUMI Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf)).

## Business context

The request groups loss ratio by conveyance.

## Data usage

Source tables: raw.eclipse_loss (LocationName, DetailedLossLocation), published.loss_claims (risk_location_id), published.claims_stats_claim_lines (location).
Proxy: no vessel or voyage column seen; location fields are the nearest available.
