# 05 Domain and Subdomain Proposal — marine_cargo_loss_ratio

## Proposed domain
`marine_cargo_loss_ratio` (display name: Marine Loss Ratio). The domain covers gross incurred loss ratio reporting for a marine portfolio by underwriting year and class of business (hull and machinery, cargo, marine liability). The name is the configured domain name; it says "cargo" but the request covers all three marine classes, which all sit in the single Solvency II marine, aviation and transport line ([Commission Delegated Regulation (EU) 2015/35](https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX%3A32015R0035#page=227)).

## Subdomains
Every one of the 15 source tables is assigned to exactly one subdomain. Tables used by more than one subdomain are listed as shared with a home subdomain.

| subdomain | business meaning | tables | shared |
|---|---|---|---|
| `underwriting` | Policies written, their periods, insurer share and gross premium; the source of written and earned premium and of the underwriting year | raw.pas_policy, raw.client_party, raw.fx_rates | raw.client_party (shared, home `underwriting`); raw.fx_rates (shared, home `underwriting`) |
| `claims` | Claims, their participations and financial movements (paid, outstanding, fees, recoveries) and the claim-to-policy link; the source of incurred losses and claim counts | raw.eclipse_loss, transform.stg__eclipse_loss, transform.int__eclipse_claims_rebuilt, transform.int__eclipse_participations_rebuilt, published.loss_claims, published.loss_claims_financial_detail, published.claim_policy, published.claims_stats_claim_lines, published.claims_stats_policy_summary | published.claim_policy (shared, home `claims`; bridges claims to policies); published.claims_stats_policy_summary (shared, home `claims`; also carries gross_premium_usd) |
| `data_quality_controls` | Results of contract checks, test runs and parsed control reports used to evidence that the data and the build reconcile | published.contract_check_results, published.test_results, published.report_parse_results | none |

Assignment check: 3 + 9 + 3 = 15 tables, each listed once.

## Shared dimensions
* **Currency / FX** (raw.fx_rates): converts every amount to USD at one fixed rate per currency; used by both `underwriting` and `claims`. Home `underwriting`.
* **Client / party** (raw.client_party): the client and broker office party; used to label policies and claims. Home `underwriting`.
* **Policy** (raw.pas_policy, bridged by published.claim_policy): the join point for premium and claims at policy grain, as the owner requires aggregation to policy level before joining.
* **Underwriting year** (derived from policy inception) and **class of business** (derived from ClassOfBusiness / risk_covered): conformed dimensions used by all KPIs.

## Rationale
The split follows the two sides of the loss ratio: premium (denominator) and losses (numerator), which is how loss ratio is defined ([incurred loss ratio - IRMI](https://www.irmi.com/term/insurance-definitions/incurred-loss-ratio); [Glossary of Insurance Terms - NAIC](https://content.naic.org/glossary-insurance-terms)) and how IUMI structures its marine statistics (premium, and paid plus outstanding claims by underwriting year) ([Scope of marine premium and loss ratio reporting - IUMI](https://iumi.com/wp-content/uploads/2025/03/Scope-of-marine-premium-and-loss-ratio-reporting.pdf#page=1)). Raw, transform and published layers of the same business object stay together, because subdomains are by business meaning, not by schema. The check and test tables have no premium or claims meaning; they support the request's "records excluded and why" output and the reconciliation to the client control, so they form their own small subdomain rather than being forced into claims.

## Alternatives
* **By class of business** (`hull`, `cargo`, `marine_liability`): rejected because every table holds all classes; class is a dimension, not a table boundary.
* **By schema layer** (`raw`, `transform`, `published`): rejected because it groups by technical lineage, not business meaning.
* **Two subdomains only** (fold `data_quality_controls` into `claims`): viable if the owner prefers fewer subdomains; the QA tables are mostly about claims sources.
* **Separate `reference` subdomain** for raw.fx_rates and raw.client_party: rejected as too small; they are shared dimensions instead.

## Owner decisions
* Confirm the three subdomain names, or fold `data_quality_controls` into `claims`.
* Confirm the display name, given the domain name says "cargo" but the scope is all marine classes.
* Confirm published.claims_stats_policy_summary is a claims-side table (it also carries gross premium and a loss ratio).

## Sources
1. [incurred loss ratio - IRMI](https://www.irmi.com/term/insurance-definitions/incurred-loss-ratio) — IRMI
2. [Glossary of Insurance Terms - NAIC](https://content.naic.org/glossary-insurance-terms) — NAIC
3. [Scope of marine premium and loss ratio reporting - IUMI](https://iumi.com/wp-content/uploads/2025/03/Scope-of-marine-premium-and-loss-ratio-reporting.pdf#page=1) — IUMI, 2025
4. [Commission Delegated Regulation (EU) 2015/35](https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX%3A32015R0035#page=227) — European Commission, 2014
