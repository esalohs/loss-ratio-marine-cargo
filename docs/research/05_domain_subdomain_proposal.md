# 05 Domain / Subdomain Proposal — marine_cargo_loss_ratio

## Proposed domain
* Name: marine_cargo_loss_ratio
* Description: Marine cargo loss ratio by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD, with general average claims tracked as their own population.

Tables are named `<schema>.<table>` within the source system "Claims and policy sources" (catalog omitted; full names are in `docs/inputs_report.md`). Data engineering is on, so the metric views will be built on the pipeline's published tables; this proposal maps the source tables so that session 20 (scope) and the design (session 23) can carry the split forward.

## Subdomains
| subdomain | description | source tables | candidate metric views | glossary terms |
|---|---|---|---|---|
| claims | Claim and loss amounts (paid, outstanding, incurred), recoveries, general average, claim counts, by conveyance and client | `raw.eclipse_loss`, `transform.stg__eclipse_loss`, `transform.int__eclipse_claims_rebuilt`, `transform.int__eclipse_participations_rebuilt`, `published.loss_claims`, `published.loss_claims_financial_detail`, `published.claims_stats_claim_lines`, `raw.client_party` (shared), `raw.fx_rates` (shared) | mv_marine_cargo_claims, mv_marine_cargo_general_average | Claim, Loss, Reserve, Incurred Loss, Gross Incurred Loss, Net Incurred Loss, Paid Loss, Recoveries, Salvage, Subrogation, General Average, Particular Average, Conveyance, Claim Count |
| premium | Policies, premium and carrier share; open-cover premium mechanics | `raw.pas_policy`, `published.claim_policy`, `raw.client_party` (shared), `raw.fx_rates` (shared) | mv_marine_cargo_premium | Policy, Participation, Client, Gross Written Premium, Earned Premium, Deposit Premium, Open Cover, Declaration, Per-Conveyance Limit |
| loss_ratio | Loss ratio KPIs combining claims and premium by underwriting year, client and conveyance | `published.claims_stats_policy_summary`, `raw.client_party` (shared), `raw.fx_rates` (shared) | mv_marine_cargo_loss_ratio | Loss Ratio, Gross Loss Ratio, Net Loss Ratio, Paid Loss Ratio, Underwriting Year, Reporting Currency |
| data_quality | Build and contract check outputs of the existing pipeline; not business data (session 20 will likely exclude them) | `published.contract_check_results`, `published.report_parse_results`, `published.test_results` | none | none |

## Shared dimensions
| table | used by subdomains | home subdomain (tie-break) |
|---|---|---|
| `raw.client_party` | claims, premium, loss_ratio | claims (6 KPIs in `02` group by client, against 4 loss ratio KPIs and 1 premium KPI) |
| `raw.fx_rates` | claims, premium, loss_ratio | claims (USD conversion of the 6 loss KPIs, against 4 loss ratio KPIs and 1 premium KPI) |

## Rationale
* Loss ratio is incurred losses over earned premium ([Glossary of Insurance Terms](https://content.naic.org/glossary-insurance-terms?id=37)), so the two inputs are separate subdomains and the ratio is a third that joins them (`02_kpi_definitions.md`).
* General average stays inside claims but gets its own metric view, because GA claims are adjusted over years ([CMI GA Guidelines and Security Forms](https://iumi.com/wp-content/uploads/2025/01/CMI_GA_Guidelines_and_Security_Forms_6422a6b569b3d.pdf)) and the request asks to track them separately.
* Conveyance is a dimension of claims, not a subdomain: the limit attaches per conveyance ([Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf)).
* With 4 candidate metric views, no subdomain comes near `max_metric_views_per_agent` (30); one Genie Agent is expected.

## Alternatives considered
* **One subdomain for everything.** Simpler, but the premium basis question (earned vs deposit, `06_precedents.md`) and the claims basis questions (gross vs net of recoveries, GA) touch different tables, so keeping them apart keeps each Gate 1 answer local to one subdomain.
* **A separate general_average subdomain.** Rejected: GA uses the same claim tables and measures; a filter and its own metric view are enough.

## Owner decisions needed
* [ ] Create the domain and subdomains in UC (opt-in)
* [ ] Confirm the data_quality tables are out of scope

## Sources
1. [Glossary of Insurance Terms](https://content.naic.org/glossary-insurance-terms?id=37) — NAIC
2. [CMI GA Guidelines and Security Forms](https://iumi.com/wp-content/uploads/2025/01/CMI_GA_Guidelines_and_Security_Forms_6422a6b569b3d.pdf) — CMI / IUMI
3. [Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf) — IUMI
