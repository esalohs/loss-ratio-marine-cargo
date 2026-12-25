---
term: Participation
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Gross Written Premium]
sources: [CRB glossary (client-owned; copied into the SDK 2026-12-22), 'https://www.lloyds.com/help/glossary-and-acronyms']
---
## Definition

Participation refers to the share or percentage of risk an insurer assumes within a policy or claim. It determines the insurer's financial responsibility when a claim is settled.

## Business context

Premium and claims are taken at the insurer's share.

## Data usage

Source tables: raw.eclipse_loss (ParticipationName, ParticipationType), transform.int__eclipse_participations_rebuilt, raw.pas_policy (hereto_share_pct)

## Values from EDA

values_from_eda: true

* raw.eclipse_loss.ParticipationType: `UW` (2280 rows), `Consortium` (1141 rows), `Pool` (1132 rows).
