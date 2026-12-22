# 02 KPI Definitions — marine_cargo_loss_ratio

## Summary
The loss ratio is incurred losses over earned premium ([Glossary of Insurance Terms](https://content.naic.org/glossary-insurance-terms?id=37)). Incurred losses are paid losses plus estimates for open claims (case reserves) and, in statutory definitions, IBNR ([Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf)). The request asks for the ratio by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD, with general average tracked separately. The source metadata has written gross premium and a carrier share but no earned or final adjusted premium column, so the premium-based KPIs are proxies until the owners confirm the premium basis (see `06_precedents.md`, `earned_premium_denominator`).

## Findings

### KPI table
| kpi | formula | numerator | denominator | grain | time_period | source | candidate_tables | proxy |
|---|---|---|---|---|---|---|---|---|
| Incurred Loss | paid + outstanding (case reserve) [+ IBNR] | paid indemnity and fees plus outstanding claim and fees | n/a | claim, movement or participation | as at valuation date, by underwriting year | [Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf) | `raw.eclipse_loss`, `transform.stg__eclipse_loss`, `published.loss_claims_financial_detail` | yes: no IBNR in metadata; paid plus case reserve only |
| Gross Incurred Loss | incurred before salvage and subrogation recoveries | paid + outstanding, recoveries not deducted | n/a | claim | as above | [Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms); [Salvage/Subrogation Is Manageable Revenue](https://assets.kpmg.com/content/dam/kpmg/pdf/2014/10/pc-actuarial-insights-oct-14.pdf) | `raw.eclipse_loss`, `published.loss_claims_financial_detail` | no |
| Net Incurred Loss (net of recoveries) | gross incurred − (salvage + subrogation + other recoveries) | gross incurred less recoveries | n/a | claim | as above | [Salvage/Subrogation Is Manageable Revenue](https://assets.kpmg.com/content/dam/kpmg/pdf/2014/10/pc-actuarial-insights-oct-14.pdf) | `raw.eclipse_loss` (`Recovery*`), `published.loss_claims_financial_detail` (`recovered_*`) | no |
| Paid Loss | sum of paid indemnity (+ paid fees) | paid amounts | n/a | movement | cumulative to valuation date | [Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf) | `raw.eclipse_loss`, `transform.int__eclipse_participations_rebuilt` | no |
| Earned Premium | written premium earned over the period of cover | premium allocated to the expired part of cover | n/a | policy | underwriting year | [Glossary of Insurance Terms](https://content.naic.org/glossary-insurance-terms?id=37) | none | not computable: no earned premium column; open-cover adjustments not in metadata |
| Gross Written Premium (carrier share) | gross premium × carrier share | `gross_premium` × `hereto_share_pct` | n/a | policy | underwriting year | [Glossary of Insurance Terms](https://content.naic.org/glossary-insurance-terms?id=37) | `raw.pas_policy`, `published.claims_stats_policy_summary` | no |
| Loss Ratio | incurred loss ÷ earned premium | incurred loss | earned premium | underwriting year × client × conveyance | underwriting year, as at valuation date | [Glossary of Insurance Terms](https://content.naic.org/glossary-insurance-terms?id=37) | `raw.pas_policy`, `raw.eclipse_loss`, `published.claims_stats_policy_summary` | yes: on written (deposit or booked) gross premium at carrier share, not earned or final adjusted premium |
| Gross Loss Ratio | gross incurred loss ÷ premium | gross incurred loss | premium (as Loss Ratio) | as Loss Ratio | as Loss Ratio | [Tokio Marine Combined Syndicate 510](https://assets.lloyds.com/media/8a6cb2ca-536c-44fd-925f-67c6b8d9028f/0510%20Tokio%20Marine%20Combined%20Syndicate%20-%200510%20-%20Q4%202024%20Syndicate%20Accounts%20Submission%20%28Mar%206%2C%202025%29-ixbrl-r1.html) | as Loss Ratio | yes: as Loss Ratio |
| Net Loss Ratio (net of recoveries) | net incurred loss ÷ premium | net incurred loss | premium (as Loss Ratio) | as Loss Ratio | as Loss Ratio | [Salvage/Subrogation Is Manageable Revenue](https://assets.kpmg.com/content/dam/kpmg/pdf/2014/10/pc-actuarial-insights-oct-14.pdf) | as Loss Ratio | yes: as Loss Ratio |
| Paid Loss Ratio | paid loss ÷ premium | paid loss | premium (as Loss Ratio) | as Loss Ratio | as Loss Ratio | [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf) | as Loss Ratio | yes: as Loss Ratio |
| General Average Incurred | incurred loss where the claim is a GA contribution | incurred on GA claims | n/a | claim | underwriting year; long development | [CMI GA Guidelines and Security Forms](https://iumi.com/wp-content/uploads/2025/01/CMI_GA_Guidelines_and_Security_Forms_6422a6b569b3d.pdf) | `raw.eclipse_loss` (GA flag from EDA) | yes: GA flag not yet identified |
| Claim Count | count of distinct claims | claims | n/a | conveyance or claim (basis to confirm) | underwriting year | [Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms) | `published.loss_claims`, `published.claims_stats_policy_summary.claims_count` | no |

### Basis choices that move the answer
* **Time basis.** Underwriting year (year of account) allocates all premiums and claims of a contract to the year it was written ([Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms)); accident year matches losses to the accident date and calendar year to the booking date ([Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf)). The request asks for underwriting year.
* **Gross vs net of recoveries.** Salvage and subrogation recoveries can be deducted from claims or tracked separately ([Salvage/Subrogation Is Manageable Revenue](https://assets.kpmg.com/content/dam/kpmg/pdf/2014/10/pc-actuarial-insights-oct-14.pdf)). Gross vs net of reinsurance is a different axis ([Tokio Marine Combined Syndicate 510](https://assets.lloyds.com/media/8a6cb2ca-536c-44fd-925f-67c6b8d9028f/0510%20Tokio%20Marine%20Combined%20Syndicate%20-%200510%20-%20Q4%202024%20Syndicate%20Accounts%20Submission%20%28Mar%206%2C%202025%29-ixbrl-r1.html)); no reinsurance columns appear in the source metadata.
* **Premium basis.** Earned premium is the standard denominator ([Glossary of Insurance Terms](https://content.naic.org/glossary-insurance-terms?id=37)); open covers start on a deposit premium adjusted against declarations ([China's revised maritime law: Impact on marine insurance | IUMI](https://iumi.com/newsletter-march-2026/chinas-revised-maritime-law-impact-on-marine-insurance/)).
* **Currency.** Losses and premium are recorded in original currency (`CurrencyCode`, `currency_code`); USD uses `raw.fx_rates.rate_to_usd` with a `rate_type` to choose (values from EDA).
* **Grouping.** Claims are grouped by conveyance because the limit attaches per conveyance ([Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf)).

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Paid / outstanding / incurred | `raw.eclipse_loss.PaidIndemnity`, `PaidFees`, `OutstandingClaim`, `OutStandingFees`, `TotalIncurred` | measures |
| Financial detail by component | `published.loss_claims_financial_detail.paid_*`, `outstanding_*`, `incurred_*`, `recovered_*`, `valued_as_of`, `is_current` | measures; valuation filter |
| Recoveries | `raw.eclipse_loss.RecoverySalvage`, `RecoverySubrogation`, `RecoveryIndemnity`, `RecoveryEstimated` | net-of-recoveries measures |
| Premium | `raw.pas_policy.gross_premium`, `hereto_share_pct`, `currency_code` | denominator (proxy) |
| Existing loss ratio | `published.claims_stats_policy_summary.loss_ratio`, `incurred_usd`, `gross_premium_usd`, `fx_rate_type`, `valuation_date` | cross-check |
| FX | `raw.fx_rates.rate_to_usd`, `rate_type`, `effective_date` | USD conversion |

## Open questions
* Is there any earned or final adjusted premium in the sources, or only booked gross premium?
* Is `TotalIncurred` equal to paid plus outstanding, and does it already net off recoveries?
* Which FX rate type and date (valuation date, transaction date, month end) apply for USD?
* Claim count basis: per claim, per conveyance or per event.

## Sources
1. [Glossary of Insurance Terms](https://content.naic.org/glossary-insurance-terms?id=37) — NAIC
2. [Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf) — NAIC
3. [Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms) — Lloyd's
4. [Tokio Marine Combined Syndicate 510](https://assets.lloyds.com/media/8a6cb2ca-536c-44fd-925f-67c6b8d9028f/0510%20Tokio%20Marine%20Combined%20Syndicate%20-%200510%20-%20Q4%202024%20Syndicate%20Accounts%20Submission%20%28Mar%206%2C%202025%29-ixbrl-r1.html) — Lloyd's syndicate accounts, March 2025
5. [Salvage/Subrogation Is Manageable Revenue](https://assets.kpmg.com/content/dam/kpmg/pdf/2014/10/pc-actuarial-insights-oct-14.pdf) — KPMG, October 2014
6. [China's revised maritime law: Impact on marine insurance | IUMI](https://iumi.com/newsletter-march-2026/chinas-revised-maritime-law-impact-on-marine-insurance/) — IUMI, March 2026
7. [Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf) — IUMI
8. [CMI GA Guidelines and Security Forms](https://iumi.com/wp-content/uploads/2025/01/CMI_GA_Guidelines_and_Security_Forms_6422a6b569b3d.pdf) — CMI / IUMI
9. [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf) — IUMI
