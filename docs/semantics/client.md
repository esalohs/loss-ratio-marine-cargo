---
term: Client
synonyms: [policyholder, assured]
domain: marine_cargo_loss_ratio
subdomain: premium
related_terms: [Loss Ratio, Policy]
sources: [CRB glossary (client-owned; copied into the SDK 2026-12-22), 'https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf']
---
## Definition

The client is the policyholder who purchases and benefits from the insurance coverage.

## Business context

The request reports loss ratio by client; the same client may appear under several names, so a cleansed or global client id is needed for grouping.

## Data usage

Source tables: raw.client_party (party_id, party_name, global_party_id, is_broker_office), raw.eclipse_loss (GlobalClientId, ClientName, CleansedClientName), raw.pas_policy (client_name, insured_name), published.loss_claims (client_party_id).
