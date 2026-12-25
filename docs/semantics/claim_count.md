---
term: Claim Count
synonyms: [Number of Claims, Claims Count]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Claim]
sources: ['https://iumi.com/wp-content/uploads/2025/03/Scope-of-marine-premium-and-loss-ratio-reporting.pdf#page=1']
---
## Definition

The number of distinct claims on a policy or group of policies.

## Business context

Shown alongside the loss ratio. Policies with no claims count zero and stay in the output.

## Data usage

Source tables: raw.eclipse_loss (BrokerClaimNumber), published.loss_claims (claim_id), published.claims_stats_policy_summary (claims_count)
