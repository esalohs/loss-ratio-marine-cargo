# 01 Terminology — marine_cargo_loss_ratio

## Summary
Marine cargo insurance covers goods in transit and, under warehouse-to-warehouse or storage extensions, goods at rest. Most cargo business is written on open covers (open policies) that attach to each shipment as it is declared, with a deposit premium that is adjusted against declared values at the end of the period. Limits attach per conveyance (vessel, voyage or storage location), which is why the request groups claims by conveyance rather than by occurrence. Loss measures (paid, outstanding, incurred) can be taken gross or net of recoveries (salvage, subrogation), and general average is a distinct, slow-adjusting claim population. Owner (CRB) glossary terms such as Claim, Loss, Policy, Reserve, Participation and Client keep their owner definitions; this document only adds marine cargo context around them.

## Findings

### Cover structure
* **Open cover / open policy.** A standing arrangement under which individual voyages are covered as they occur and certificates are issued for them ([Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf)).
* **Declarations.** The insured reports each shipment and its value under the open cover; the declared values drive the final premium ([Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf)).
* **Deposit premium and adjustment.** Open policies often carry a minimum and deposit premium at inception; the premium is later calculated against actual shipments ([China's revised maritime law: Impact on marine insurance | IUMI](https://iumi.com/newsletter-march-2026/chinas-revised-maritime-law-impact-on-marine-insurance/)). Until that adjustment is booked, a loss ratio on deposit premium is provisional.
* **Conveyance and per-conveyance limit.** The limit is the maximum liability for any one conveyance or location ([Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf)). Cover follows the carrying conveyance and the voyage, warehouse to warehouse ([Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf)).
* **Institute Cargo Clauses A/B/C.** The standard London market clause set for cargo; A is the broadest (all risks), B and C name perils ([Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf); [LMA - Wordings](https://lmalloyds.com/specialist-areas/underwriting/wordings/)).
* **Subscription market.** A cargo risk is usually placed with one limit shared horizontally by several carriers, each writing a percentage line; this matches the owner term Participation and the `hereto_share_pct` column (see `05`). The domain context states no layer allocation is needed for this book.

### Loss terms
* **General average (GA).** A reasonable sacrifice or expenditure made at a time of peril for the common safety of ship and cargo, shared by all interests in proportion to their values ([Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms)). The current rules are the York-Antwerp Rules 2016 ([York-Antwerp Rules (YAR) - Comite Maritime International - CMI](https://comitemaritime.org/work/york-antwerp-rules-yar/)). Adjustment is done by average adjusters after security (bonds, guarantees) is collected, which takes years ([CMI GA Guidelines and Security Forms](https://iumi.com/wp-content/uploads/2025/01/CMI_GA_Guidelines_and_Security_Forms_6422a6b569b3d.pdf)).
* **Particular average.** A partial loss that falls on one interest only and is not shared; the statutory reference is the Marine Insurance Act 1906, s.64 ([Marine Insurance Act 1906 (PDF)](https://www.legislation.gov.uk/ukpga/1906/41/pdfs/ukpga_19060041_en.pdf)).
* **Salvage.** Charges for saving property from peril, recoverable under the policy ([Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf)); salvage proceeds are also a recovery that reduces the insurer's net loss.
* **Subrogation.** After indemnifying the assured, the insurer is subrogated to all the assured's rights and remedies in respect of the loss ([Marine Insurance Act 1906, s.79](https://www.legislation.gov.uk/ukpga/Edw7/6/41/section/79)).
* **Recoveries.** Amounts recovered through salvage or subrogation. Lloyd's reports gross claims net of salvage and other recoveries but before reinsurance recoveries ([Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms)); insurers may also carry reserves gross and track salvage and subrogation separately ([Salvage/Subrogation Is Manageable Revenue](https://assets.kpmg.com/content/dam/kpmg/pdf/2014/10/pc-actuarial-insights-oct-14.pdf)). "Gross" therefore needs a stated convention in this build.

### Time bases
* **Underwriting year / year of account.** The year to which a contract is allocated and into which all its premiums and claims are payable ([Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms)).
* **Accident year** groups losses by the date the accident occurred; **calendar year** groups transactions by the date they are booked ([Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf)).

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Underwriting year | `raw.pas_policy.inception`, `raw.eclipse_loss.PolicyInception`, `published.claim_policy.policy_effective_date` | dimension (year of policy inception; to confirm at Gate 1) |
| Conveyance / location | `raw.eclipse_loss.LocationName`, `DetailedLossLocation`; `published.loss_claims.risk_location_id`; `published.claims_stats_claim_lines.location` | dimension; no vessel or voyage column seen in metadata |
| Recoveries | `raw.eclipse_loss.RecoverySalvage`, `RecoverySubrogation`, `RecoveryIndemnity`, `RecoveryEstimated`; `published.loss_claims_financial_detail.recovered_*` | measure (gross vs net of recoveries) |
| Participation / subscription share | `raw.pas_policy.hereto_share_pct`, `raw.eclipse_loss.ParticipationType`, `ParticipationName` | measure weight / dimension |
| General average | `raw.eclipse_loss.ClaimType`, `ClaimDescription`; `published.loss_claims.cause_of_loss_code` | filter (values from EDA) |
| Original vs reporting currency | `raw.eclipse_loss.CurrencyCode`, `raw.pas_policy.currency_code`, `raw.fx_rates` | dimension; conversion to USD |
| Client | `raw.client_party`, `raw.eclipse_loss.GlobalClientId`, `ClientName` | dimension |

## Open questions
* Which field identifies the conveyance (vessel and voyage, or storage location)? Metadata shows only location fields.
* How is a general average claim flagged (claim type, cause of loss code, description)? Deferred to EDA.
* Is the underwriting year the policy inception year?
* Does "gross" mean before salvage and subrogation recoveries (the request's meaning) or the Lloyd's convention (after salvage, before reinsurance)?

## Sources
1. [Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf) — IUMI
2. [China's revised maritime law: Impact on marine insurance | IUMI](https://iumi.com/newsletter-march-2026/chinas-revised-maritime-law-impact-on-marine-insurance/) — IUMI, March 2026
3. [Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms) — Lloyd's
4. [LMA - Wordings](https://lmalloyds.com/specialist-areas/underwriting/wordings/) — Lloyd's Market Association
5. [York-Antwerp Rules (YAR) - Comite Maritime International - CMI](https://comitemaritime.org/work/york-antwerp-rules-yar/) — CMI
6. [CMI GA Guidelines and Security Forms](https://iumi.com/wp-content/uploads/2025/01/CMI_GA_Guidelines_and_Security_Forms_6422a6b569b3d.pdf) — CMI / IUMI, October 2022
7. [Marine Insurance Act 1906, s.79](https://www.legislation.gov.uk/ukpga/Edw7/6/41/section/79) — legislation.gov.uk
8. [Marine Insurance Act 1906 (PDF)](https://www.legislation.gov.uk/ukpga/1906/41/pdfs/ukpga_19060041_en.pdf) — legislation.gov.uk
9. [Salvage/Subrogation Is Manageable Revenue](https://assets.kpmg.com/content/dam/kpmg/pdf/2014/10/pc-actuarial-insights-oct-14.pdf) — KPMG, October 2014
10. [Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf) — NAIC
