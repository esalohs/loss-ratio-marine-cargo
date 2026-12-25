---
term: Underwriting Year
synonyms: [UW Year, Year of Account, UWY]
domain: marine_cargo_loss_ratio
subdomain: underwriting
related_terms: [Immature Underwriting Year, Gross Incurred Loss Ratio]
sources: ['https://www.lloyds.com/market-resources/requirements-and-standards/lloyds-requirements-of-the-council/operating-at-lloyds/syndicate-accounting/underwriting-year-accounts', 'https://content.naic.org/sites/default/files/pfr-24.pdf#page=18']
---
## Definition

The year to which a policy and all its premium and claims are allocated, determined by the policy inception date.

## Business context

The time dimension of the loss ratio. Claims follow their policy's inception year, not the loss date.

## Data usage

Source tables: raw.pas_policy (inception), raw.eclipse_loss (PolicyInception), published.claim_policy (policy_effective_date)
