---
term: Policy
domain: marine_cargo_loss_ratio
subdomain: premium
related_terms: [Open Cover, Underwriting Year, Gross Written Premium]
sources: [CRB glossary (client-owned; copied into the SDK 2026-12-22), 'https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf', 'https://iumi.com/newsletter-march-2026/chinas-revised-maritime-law-impact-on-marine-insurance/']
---
## Definition

A policy is a contractual agreement between insurers and the insured specifying coverage terms and limits. The contract governs when and how the insurer must respond to a covered event.

## Business context

Most cargo business is written on open covers that attach to each declared shipment; premium starts as a deposit and is adjusted against declarations ([IUMI Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf); [China's revised maritime law: Impact on marine insurance | IUMI](https://iumi.com/newsletter-march-2026/chinas-revised-maritime-law-impact-on-marine-insurance/)).

## Data usage

Source tables: raw.pas_policy (policy_id, policy_number, inception, expiration, risk_covered), published.claim_policy (claim_policy_id, pas_policy_id, policy_effective_date), raw.eclipse_loss (PASPolicyId, PolicyNumber).

## Values from EDA

values_from_eda: true

Code values for `risk_covered` (raw.pas_policy) are not documented in the metadata. Deep EDA lists the observed values; their meanings are not guessed here.
