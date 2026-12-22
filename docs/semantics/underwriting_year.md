---
term: Underwriting Year
synonyms: [year of account, UWY]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Loss Ratio, Policy]
sources: ['https://www.lloyds.com/help/glossary-and-acronyms']
---
## Definition

Underwriting year (Lloyd's year of account) is the year to which a contract is allocated and into which all its premiums and claims are payable ([Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms)).

## Business context

The request's time basis for loss ratio.

## Data usage

Source tables: raw.pas_policy (inception), raw.eclipse_loss (PolicyInception), published.claim_policy (policy_effective_date).
Proxy: year of policy inception, to confirm at Gate 1.
