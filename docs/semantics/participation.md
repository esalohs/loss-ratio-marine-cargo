---
term: Participation
synonyms: [hereto share, line, signed line]
domain: marine_cargo_loss_ratio
subdomain: premium
related_terms: [Gross Written Premium, Policy]
sources: [CRB glossary (client-owned; copied into the SDK 2026-12-22), 'https://www.lloyds.com/help/glossary-and-acronyms']
---
## Definition

Participation refers to the share or percentage of risk an insurer assumes within a policy or claim. It determines the insurer's financial responsibility when a claim is settled.

## Business context

Cargo risks are usually placed in the subscription market, with several carriers each writing a percentage line of one limit; amounts at carrier share are the 100% amount times that line.

## Data usage

Source tables: raw.pas_policy (hereto_share_pct), raw.eclipse_loss (ParticipationType, ParticipationName, ParticipationDescription), transform.int__eclipse_participations_rebuilt (part_id), published.claims_stats_policy_summary (hereto_share_pct).

## Values from EDA

values_from_eda: true

Code values for `ParticipationType` (raw.eclipse_loss) are not documented in the metadata. Deep EDA lists the observed values; their meanings are not guessed here.
