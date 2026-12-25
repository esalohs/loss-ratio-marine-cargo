# 02 KPI Definitions — marine_cargo_loss_ratio

## Summary
The headline KPI is the gross incurred loss ratio: incurred losses divided by earned premium ([incurred loss ratio - IRMI](https://www.irmi.com/term/insurance-definitions/incurred-loss-ratio); [Glossary of Insurance Terms - NAIC](https://content.naic.org/glossary-insurance-terms)). The industry definition of incurred losses can include IBNR and loss adjustment expense ([NAIC Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf#page=7)); the owner's domain context narrows it to paid plus outstanding case reserves plus allocated claims expenses, less salvage and subrogation, excluding IBNR, gross of outward reinsurance and before brokerage, on an underwriting-year (policy inception) basis, in USD at a single fixed rate per currency. The owner context wins where it differs from the industry definition. Earned premium for cargo needs voyage dates or declarations that the source metadata does not show, so earned premium and the ratios built on it are proxies.

## Findings

### Owner rules applied to every KPI (from the domain context)
* Grain: aggregate each table to policy level before joining; keep policies with no claims (their premium stays in the denominator).
* Period: underwriting year = year of policy inception, consistent with Lloyd's year-of-account allocation by inception date ([Underwriting Year Accounts - Lloyd's](https://www.lloyds.com/market-resources/requirements-and-standards/lloyds-requirements-of-the-council/operating-at-lloyds/syndicate-accounting/underwriting-year-accounts)).
* Totals: sum of losses over sum of premium, never an average of ratios. Ratio is null where earned premium <= 0.
* Earning: annual policies (typically hull and liability) pro rata by day to the valuation date; single-voyage cargo across the voyage dates; open covers from declarations, not the deposit premium ([Institute and Faculty of Actuaries marine paper](https://www.actuaries.org.uk/system/files/documents/pdf/0467-0530.pdf#page=12); [China's revised maritime law: Impact on marine insurance | IUMI](https://iumi.com/newsletter-march-2026/chinas-revised-maritime-law-impact-on-marine-insurance/)).
* Maturity: recent underwriting years are immature because claims are still developing ([IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=42)).

### KPI table
| kpi | formula | numerator | denominator | grain | time_period | source | candidate_tables | proxy |
|---|---|---|---|---|---|---|---|---|
| Gross Incurred Loss Ratio | incurred_losses / earned_premium (null if earned_premium <= 0) | Incurred Losses | Earned Premium | policy, rolled up to underwriting year x class of business, year total, portfolio total | underwriting year (policy inception), valued at valuation date | [incurred loss ratio - IRMI](https://www.irmi.com/term/insurance-definitions/incurred-loss-ratio) | raw.eclipse_loss, raw.pas_policy, raw.fx_rates, published.loss_claims_financial_detail, published.claim_policy | yes: denominator is pro rata earned premium over the policy period for all classes (no voyage dates or declarations in the metadata) |
| Incurred Losses | paid_losses + outstanding_reserves + allocated_claims_expenses - (salvage + subrogation); IBNR excluded | paid + outstanding + ALAE - recoveries | n/a | claim, rolled up to policy | underwriting year | [NAIC Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf#page=7) (industry form includes IBNR; excluded per owner) | raw.eclipse_loss, transform.stg__eclipse_loss, published.loss_claims_financial_detail | no |
| Paid Losses | sum of paid indemnity (USD) | paid indemnity | n/a | claim -> policy | underwriting year | [incurred loss ratio - IRMI](https://www.irmi.com/term/insurance-definitions/incurred-loss-ratio) | raw.eclipse_loss.PaidIndemnity, published.loss_claims_financial_detail.paid_claim | no |
| Outstanding Reserves | sum of outstanding case reserves (USD) | outstanding claim | n/a | claim -> policy | underwriting year, at valuation date | [incurred but not reported - IRMI](https://www.irmi.com/term/insurance-definitions/incurred-but-not-reported) (case reserves vs IBNR) | raw.eclipse_loss.OutstandingClaim, published.loss_claims_financial_detail.outstanding_claim | no |
| Allocated Claims Expenses | paid fees + outstanding fees (USD) | ALAE | n/a | claim -> policy | underwriting year | [allocated loss adjustment expense - IRMI](https://www.irmi.com/term/insurance-definitions/allocated-loss-adjustment-expense) | raw.eclipse_loss.PaidFees, OutStandingFees; published.loss_claims_financial_detail.paid_expense, outstanding_expense | yes: fee columns taken as ALAE (owner to confirm) |
| Recoveries | salvage + subrogation received (USD) | RecoverySalvage + RecoverySubrogation | n/a | claim -> policy | underwriting year | [Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms) | raw.eclipse_loss.RecoverySalvage, RecoverySubrogation; published.loss_claims_financial_detail.recovered_total | no |
| Earned Premium | gross_premium x share x (days elapsed to min(valuation_date, expiry) / policy days), floored at 0 and capped at 1 of term | written premium x earned fraction | n/a | policy | underwriting year, to valuation date | [NAIC Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf#page=7); [NAIC pfr-24](https://content.naic.org/sites/default/files/pfr-24.pdf#page=18) | raw.pas_policy (gross_premium, inception, expiration, hereto_share_pct, currency_code), raw.fx_rates | yes: pro rata over policy period for cargo too (standard: voyage dates for single voyage, declarations for open covers) |
| Gross Written Premium | sum of gross premium at the insurer's share (USD) | gross_premium | n/a | policy | underwriting year | [Scope of marine premium and loss ratio reporting - IUMI](https://iumi.com/wp-content/uploads/2025/03/Scope-of-marine-premium-and-loss-ratio-reporting.pdf#page=1) | raw.pas_policy, published.claims_stats_policy_summary.gross_premium_usd | no |
| Paid Loss Ratio | paid_losses / earned_premium | Paid Losses | Earned Premium | as Gross Incurred Loss Ratio | underwriting year | [incurred loss ratio - IRMI](https://www.irmi.com/term/insurance-definitions/incurred-loss-ratio) (paid vs incurred basis) | as above | yes: same earned premium proxy |
| Claim Count | count(distinct claim) with at least one movement, per policy | claims | n/a | claim -> policy | underwriting year | [Scope of marine premium and loss ratio reporting - IUMI](https://iumi.com/wp-content/uploads/2025/03/Scope-of-marine-premium-and-loss-ratio-reporting.pdf#page=1) | raw.eclipse_loss.BrokerClaimNumber, published.loss_claims.claim_id, published.claims_stats_policy_summary.claims_count | no |
| Written-Premium Loss Ratio (IUMI basis) | (paid + outstanding) / gross premium | paid + outstanding | gross written premium | underwriting year | underwriting year x development year | [Global Marine Insurance Report 2024 - IUMI](https://iumi.com/wp-content/uploads/2025/10/Global_Marine_Insurance_Report_2024.pdf#page=30) | published.claims_stats_policy_summary (loss_ratio, incurred_usd, gross_premium_usd) | no (benchmark-comparable; not the owner's headline KPI) |
| Ultimate Loss Ratio | (incurred + IBNR) / earned premium | ultimate losses | earned premium | underwriting year | underwriting year | [ultimate loss - IRMI](https://www.irmi.com/term/insurance-definitions/ultimate-loss) | none | not computable (IBNR excluded and not in the data) |

### Excluded-record flags (owner rules, reported separately)
Claims with no matching policy; loss date outside the policy (or voyage) period; missing currency; zero or negative earned premium. These are data quality flags, not KPIs; they feed the "records excluded and why" list in the request.

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Policy-level aggregation before join | raw.pas_policy.policy_number, raw.eclipse_loss.PolicyNumber, PASPolicyId | join key at policy grain |
| Existing loss ratio column | published.claims_stats_policy_summary.loss_ratio | comparison only: built on gross premium, not earned premium |
| Valuation date | published.claims_stats_policy_summary.valuation_date, published.loss_claims_financial_detail.valued_as_of | filter / earning cut-off |
| Single fixed FX rate | raw.fx_rates.rate_type, rate_to_usd | conversion |
| Loss date | raw.eclipse_loss.IncidentDate, published.loss_claims.accident_date | flag (outside policy period) |

## Open questions
* Valuation date: the context says "today"; the control is as of 2026-12-20. Owner to confirm which date earning and reserves use.
* Which fee columns are ALAE, and whether `RecoveryIndemnity` / `RecoveryEstimated` belong in recoveries (the context names only salvage and subrogation received).
* The immaturity threshold (how many recent underwriting years are flagged).
* Whether the claims sources are already at the insurer's share or at 100%.

## Sources
1. [incurred loss ratio - IRMI](https://www.irmi.com/term/insurance-definitions/incurred-loss-ratio) — IRMI
2. [Glossary of Insurance Terms - NAIC](https://content.naic.org/glossary-insurance-terms) — NAIC
3. [NAIC Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf#page=7) — NAIC
4. [NAIC pfr-24](https://content.naic.org/sites/default/files/pfr-24.pdf#page=18) — NAIC
5. [ultimate loss - IRMI](https://www.irmi.com/term/insurance-definitions/ultimate-loss) — IRMI
6. [allocated loss adjustment expense - IRMI](https://www.irmi.com/term/insurance-definitions/allocated-loss-adjustment-expense) — IRMI
7. [incurred but not reported - IRMI](https://www.irmi.com/term/insurance-definitions/incurred-but-not-reported) — IRMI
8. [Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms) — Lloyd's
9. [Underwriting Year Accounts - Lloyd's](https://www.lloyds.com/market-resources/requirements-and-standards/lloyds-requirements-of-the-council/operating-at-lloyds/syndicate-accounting/underwriting-year-accounts) — Lloyd's
10. [Institute and Faculty of Actuaries marine paper](https://www.actuaries.org.uk/system/files/documents/pdf/0467-0530.pdf#page=12) — IFoA
11. [Scope of marine premium and loss ratio reporting - IUMI](https://iumi.com/wp-content/uploads/2025/03/Scope-of-marine-premium-and-loss-ratio-reporting.pdf#page=1) — IUMI, 2025
12. [Global Marine Insurance Report 2024 - IUMI](https://iumi.com/wp-content/uploads/2025/10/Global_Marine_Insurance_Report_2024.pdf#page=30) — IUMI, 2025
13. [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=42) — IUMI, 2026
14. [China's revised maritime law: Impact on marine insurance | IUMI](https://iumi.com/newsletter-march-2026/chinas-revised-maritime-law-impact-on-marine-insurance/) — IUMI, March 2026
