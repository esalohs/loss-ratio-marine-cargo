# 01 Terminology and Domain Overview — marine_cargo_loss_ratio

## Summary
The domain is the gross incurred loss ratio of a marine insurance portfolio, analysed by underwriting year and class of business (hull and machinery, cargo, marine liability). The core entities are the policy (with its premium, inception and expiry), the claim and its financial movements (paid, outstanding, fees, recoveries), the client and the insurer's participation. Marine has its own vocabulary for cover types (open cover, single voyage policy, declarations, deposit premium) and loss types (general average, particular average, salvage, subrogation). The owner glossary in `docs/glossary/shared/` defines Claim, Claim section, Claimant, Client, Coverage, Damage, Incident, Insurer, Layer, Loss, Movement, Participation, Placement, Policy, Reserve and Settlement; those definitions win over this research and are not restated here. The source tables are synthetic test data (their table comments say so).

## Findings

### Classes of business
* **Hull and machinery (H&M)** is insurance on the ship itself and its machinery and equipment, the physical-damage cover for the vessel ([Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms); [Glossary of Marine Terms - The Canadian Board of Marine Underwriters](https://cbmu.com/resources/glossary-of-marine-terms)).
* **Cargo insurance** covers goods in transit against loss or damage during a voyage or shipment ([Definitions in Marine Insurance - Greenwoods](https://greenwoods.org/definitions-in-marine-insurance/)). Under Solvency II the marine, aviation and transport line explicitly includes damage to or loss of goods in transit irrespective of the form of transport ([CEIOPS Final Advice - Technical Provisions Segmentation](https://register.eiopa.europa.eu/CEIOPS-Archive/Documents/Advices/CEIOPS-L2-Final-Advice-Technical-Provisions-Segmentation.pdf#page=10)).
* **Marine liability / P&I** is the shipowner's and operator's liability insurance (cargo liability, collision liability beyond hull cover, pollution, crew and personal injury), traditionally placed with Protection and Indemnity clubs ([Glossary of Marine Terms - The Canadian Board of Marine Underwriters](https://cbmu.com/resources/glossary-of-marine-terms)). IUMI reports marine liability other than International Group P&I as 7.55% of global marine premium in 2024 ([Steady insurance markets for hull and cargo in 2024 ... reports IUMI](https://iumi.com/news/press-release/steady-insurance-markets-for-hull-and-cargo-in-2024-but-offshore-energy-business-is-challenged-headwinds-loom-for-all-markets-reports-iumi/)).

### Cover forms and premium
* **Open cover (open policy)**: a standing cargo arrangement, usually for a year, that automatically covers shipments as they are declared, with a certificate issued per declaration ([Definitions in Marine Insurance - Greenwoods](https://greenwoods.org/definitions-in-marine-insurance/); [ASEAN freight forwarders cargo policy coverage](https://asean.org/wp-content/uploads/images/2015/september/transport-facilitation/batch-1/Risk-Management/AFFA%20Chap4%20Cargo%20Pol%20Coverage_ASEAN%20disclaimer.pdf#page=19)).
* **Declaration**: the insured's report of each shipment attaching to an open cover; each declaration can trigger a certificate and a premium calculation ([ASEAN freight forwarders cargo policy coverage](https://asean.org/wp-content/uploads/images/2015/september/transport-facilitation/batch-1/Risk-Management/AFFA%20Chap4%20Cargo%20Pol%20Coverage_ASEAN%20disclaimer.pdf#page=19)).
* **Single voyage policy**: insurance for one particular voyage from one named place to another ([Swiss Re sigma No 4/2013](https://www.swissre.com/dam/jcr%3Aa921bd5a-fc50-447a-9718-c0140caa4db7/sigma%2B4_2013_en.pdf#page=5)).
* **Deposit premium**: a provisional premium paid up front under an open cover or adjustable facility and adjusted when actual declarations are known ([CII M90 Cargo and goods in transit, chapter 6](https://high5store.s3.amazonaws.com/bimtech/books_CII/M90TB0_2019-20_%5Blow-res%5D.pdf#page=161); [China's revised maritime law: Impact on marine insurance | IUMI](https://iumi.com/newsletter-march-2026/chinas-revised-maritime-law-impact-on-marine-insurance/)).
* **Earned premium**: the portion of the total premium corresponding to the coverage provided during a period ([NAIC Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf#page=7)); annual policies are commonly earned pro rata (365ths), while cargo covers earn on the transit exposure ([Institute and Faculty of Actuaries marine paper](https://www.actuaries.org.uk/system/files/documents/pdf/0467-0530.pdf#page=12)).

### Losses and recoveries
* **General average**: a loss or expenditure deliberately and reasonably incurred for the common safety of ship and cargo, shared rateably by all interests ([Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms)).
* **Particular average**: a partial loss borne by one insured interest alone ([Marine Insurance Terms: A Useful Glossary](https://studylib.net/doc/25829769/useful-marine-insurance-terms)).
* **Salvage**: value recovered from damaged property, or the award for saving property at sea ([Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms)).
* **Subrogation**: the insurer's right, after paying a claim, to recover from the party responsible for the loss ([Marine Insurance Terms: A Useful Glossary](https://studylib.net/doc/25829769/useful-marine-insurance-terms)).
* **Allocated loss adjustment expense (ALAE)**: loss adjustment expenses assignable to specific claims; others are unallocated (ULAE) ([allocated loss adjustment expense - IRMI](https://www.irmi.com/term/insurance-definitions/allocated-loss-adjustment-expense); [loss adjustment expense - IRMI](https://www.irmi.com/term/insurance-definitions/loss-adjustment-expense)).
* **IBNR**: estimated liability for events that have occurred but are not yet reported ([incurred but not reported - IRMI](https://www.irmi.com/term/insurance-definitions/incurred-but-not-reported)). The owner's domain context excludes IBNR.

### Time bases
* **Underwriting year / year of account**: the year to which a contract is allocated, by inception date; Lloyd's allocates premiums and claims to the year of account in which the contract incepts and keeps it open for three years ([Underwriting Year Accounts - Lloyd's](https://www.lloyds.com/market-resources/requirements-and-standards/lloyds-requirements-of-the-council/operating-at-lloyds/syndicate-accounting/underwriting-year-accounts)).
* **Accident year** groups losses by the year the loss occurred ([NAIC pfr-24](https://content.naic.org/sites/default/files/pfr-24.pdf#page=18)). The owner's context uses underwriting year (policy inception), not loss year.
* **Immaturity**: underwriting-year results develop over several years; the youngest years are estimates ([IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=42)).

### Data model
IUMI's reporting scope is built on gross premium and underwriting-year loss ratios with paid and outstanding claims by development year ([Scope of marine premium and loss ratio reporting - IUMI](https://iumi.com/wp-content/uploads/2025/03/Scope-of-marine-premium-and-loss-ratio-reporting.pdf#page=1)). The source tables follow a broker claims model: a loss record per claim and participation with movements (paid, outstanding, fees, recoveries), a policy register with written premium and share, and FX rates.

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Class of business | raw.eclipse_loss.ClassOfBusiness, raw.pas_policy.risk_covered | dimension (coded; values from EDA) |
| Underwriting year = policy inception | raw.pas_policy.inception, raw.eclipse_loss.PolicyInception, published.claim_policy.policy_effective_date | dimension (year of inception) |
| Earned premium | raw.pas_policy.gross_premium, inception, expiration, hereto_share_pct | measure (pro rata proxy) |
| Paid / outstanding | raw.eclipse_loss.PaidIndemnity, OutstandingClaim; published.loss_claims_financial_detail.paid_total, outstanding_total | measures |
| ALAE | raw.eclipse_loss.PaidFees, OutStandingFees; published.loss_claims_financial_detail.paid_expense, outstanding_expense | measure (fees taken as ALAE; owner to confirm) |
| Salvage / subrogation | raw.eclipse_loss.RecoverySalvage, RecoverySubrogation | measure (deducted) |
| FX to USD | raw.fx_rates.rate_to_usd, rate_type | conversion (single fixed rate per currency) |
| Participation | raw.eclipse_loss.ParticipationType, transform.int__eclipse_participations_rebuilt.part_id, raw.pas_policy.hereto_share_pct | dimension / share |

## Open questions
* Which `ClassOfBusiness` / `risk_covered` codes map to hull and machinery, cargo and marine liability. A read-only distinct-value check in this session found only `Marine Cargo` (ClassOfBusiness), `Cargo` (ClaimType) and `CARGO INTERNATIONAL` (risk_covered); no hull or marine liability rows exist, so those classes would show as empty unless the owner supplies a mapping or data.
* Whether cargo policies are single voyage or open covers is not visible in metadata; no voyage dates or declaration tables were found.
* Whether fee columns are allocated claims expenses (ALAE) in the owner's sense.
* Which `rate_type` in `fx_rates` is the "single fixed rate per currency".

## Sources
1. [Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms) — Lloyd's
2. [Glossary of Marine Terms - The Canadian Board of Marine Underwriters](https://cbmu.com/resources/glossary-of-marine-terms) — CBMU
3. [Definitions in Marine Insurance - Greenwoods](https://greenwoods.org/definitions-in-marine-insurance/) — Greenwoods
4. [Swiss Re sigma No 4/2013](https://www.swissre.com/dam/jcr%3Aa921bd5a-fc50-447a-9718-c0140caa4db7/sigma%2B4_2013_en.pdf#page=5) — Swiss Re, 2013
5. [ASEAN freight forwarders cargo policy coverage](https://asean.org/wp-content/uploads/images/2015/september/transport-facilitation/batch-1/Risk-Management/AFFA%20Chap4%20Cargo%20Pol%20Coverage_ASEAN%20disclaimer.pdf#page=19) — ASEAN, 2015
6. [CII M90 Cargo and goods in transit, chapter 6](https://high5store.s3.amazonaws.com/bimtech/books_CII/M90TB0_2019-20_%5Blow-res%5D.pdf#page=161) — Chartered Insurance Institute, 2019-20
7. [Marine Insurance Terms: A Useful Glossary](https://studylib.net/doc/25829769/useful-marine-insurance-terms) — studylib
8. [allocated loss adjustment expense - IRMI](https://www.irmi.com/term/insurance-definitions/allocated-loss-adjustment-expense) — IRMI
9. [loss adjustment expense - IRMI](https://www.irmi.com/term/insurance-definitions/loss-adjustment-expense) — IRMI
10. [incurred but not reported - IRMI](https://www.irmi.com/term/insurance-definitions/incurred-but-not-reported) — IRMI
11. [Underwriting Year Accounts - Lloyd's](https://www.lloyds.com/market-resources/requirements-and-standards/lloyds-requirements-of-the-council/operating-at-lloyds/syndicate-accounting/underwriting-year-accounts) — Lloyd's
12. [NAIC Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf#page=7) — NAIC
13. [NAIC pfr-24](https://content.naic.org/sites/default/files/pfr-24.pdf#page=18) — NAIC
14. [Institute and Faculty of Actuaries marine paper](https://www.actuaries.org.uk/system/files/documents/pdf/0467-0530.pdf#page=12) — IFoA
15. [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=42) — IUMI, 2026
16. [Scope of marine premium and loss ratio reporting - IUMI](https://iumi.com/wp-content/uploads/2025/03/Scope-of-marine-premium-and-loss-ratio-reporting.pdf#page=1) — IUMI, 2025
17. [CEIOPS Final Advice - Technical Provisions Segmentation](https://register.eiopa.europa.eu/CEIOPS-Archive/Documents/Advices/CEIOPS-L2-Final-Advice-Technical-Provisions-Segmentation.pdf#page=10) — CEIOPS/EIOPA
18. [China's revised maritime law: Impact on marine insurance | IUMI](https://iumi.com/newsletter-march-2026/chinas-revised-maritime-law-impact-on-marine-insurance/) — IUMI, March 2026
19. [Steady insurance markets for hull and cargo in 2024 ... reports IUMI](https://iumi.com/news/press-release/steady-insurance-markets-for-hull-and-cargo-in-2024-but-offshore-energy-business-is-challenged-headwinds-loom-for-all-markets-reports-iumi/) — IUMI
