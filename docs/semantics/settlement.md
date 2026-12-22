---
term: Settlement
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Movement, Claim]
sources: [CRB glossary (client-owned; copied into the SDK 2026-12-22), 'https://iumi.com/wp-content/uploads/2025/01/CMI_GA_Guidelines_and_Security_Forms_6422a6b569b3d.pdf']
---
## Definition

Settlement is the process of finalising and discharging the insurer's financial obligation by paying the agreed compensation for a claim section, based on all validated movements and adjustments.

## Business context

General average claims settle only after the average adjustment, which can take years after the casualty ([CMI GA Guidelines and Security Forms](https://iumi.com/wp-content/uploads/2025/01/CMI_GA_Guidelines_and_Security_Forms_6422a6b569b3d.pdf)).

## Data usage

Source tables: raw.eclipse_loss (ActualSettlementDate), published.claims_stats_claim_lines (settled), published.loss_claims (close_date).
