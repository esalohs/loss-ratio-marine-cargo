---
term: Class of Business
synonyms: [CoB, Line of Business, Class]
domain: marine_cargo_loss_ratio
subdomain: underwriting
related_terms: [Hull and Machinery, Marine Cargo Insurance, Marine Liability]
sources: ['https://register.eiopa.europa.eu/CEIOPS-Archive/Documents/Advices/CEIOPS-L2-Final-Advice-Technical-Provisions-Segmentation.pdf#page=10', 'https://cbmu.com/resources/glossary-of-marine-terms']
---
## Definition

The marine line a policy or claim belongs to: hull and machinery, cargo, or marine liability.

## Business context

The second dimension of the loss ratio. The request asks for H&M, cargo and marine liability.

## Data usage

Source tables: raw.eclipse_loss (ClassOfBusiness, ClaimType), raw.pas_policy (risk_covered)

## Values from EDA

values_from_eda: true

* raw.eclipse_loss.ClassOfBusiness: `Marine Cargo` (4553 rows); no other value.
* raw.eclipse_loss.ClaimType: `Cargo` (4553 rows).
* raw.pas_policy.risk_covered: `CARGO INTERNATIONAL` (219 rows).

No hull or marine liability codes appear in the data; their mapping is an owner question.
