---
term: Claim Count
synonyms: [number of claims]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Claim]
sources: ['https://www.lloyds.com/help/glossary-and-acronyms']
---
## Definition

Claim count is the number of distinct claims in a portfolio and period, on a stated counting basis (per claim, per conveyance or per event).

## Business context

A precedent counts per event to avoid double counting (see 06_precedents.md).

## Data usage

Source tables: published.loss_claims (claim_id), raw.eclipse_loss (BrokerClaimNumber, lloydscatastrophecode), published.claims_stats_policy_summary (claims_count).
