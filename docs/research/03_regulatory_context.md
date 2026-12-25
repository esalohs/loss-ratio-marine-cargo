# 03 Regulatory Context — marine_cargo_loss_ratio

## Summary
The source tables are synthetic test data (every table comment says "Synthetic test data"), so no regulator receives these figures and no personal data rules bind the build beyond normal handling of client and claimant names. The research still matters because it fixes the reporting conventions the KPIs should follow: Lloyd's year-of-account (underwriting year) allocation by inception date, the Solvency II "marine, aviation and transport" line of business, the NAIC Ocean Marine line in US statutory statements, and IFRS 17 annual cohorts. None of these regimes mandates the owner's exact loss ratio definition; it is a management KPI.

## Findings

### Lloyd's year of account
Lloyd's allocates premiums and claims to the year of account in which the contract incepts, and keeps each year of account open for three years before closure by reinsurance to close ([Underwriting Year Accounts - Lloyd's](https://www.lloyds.com/market-resources/requirements-and-standards/lloyds-requirements-of-the-council/operating-at-lloyds/syndicate-accounting/underwriting-year-accounts)). Lloyd's publishes market statistics, including loss ratios, at year-of-account level ([Lloyd's Statistics - Lloyd's](https://www.lloyds.com/market-resources/insights-hub/statistics)), and its performance oversight compares each syndicate's loss ratios by class of business with plan and benchmark pricing ([Performance Oversight - Lloyd's](https://www.lloyds.com/news-and-insights/data-and-research/market-data/performance-oversight)). This matches the owner's rule of assigning claims to the policy's inception year.

### Solvency II line of business
Commission Delegated Regulation (EU) 2015/35, Annex I, defines "marine, aviation and transport insurance" as obligations covering liabilities arising out of the use of ships, vessels or boats on the sea, lakes, rivers or canals, including carrier's liability ([Commission Delegated Regulation (EU) 2015/35](https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX%3A32015R0035#page=227)). The CEIOPS segmentation advice summarises the line as damage or loss to vessels and aircraft and damage to or loss of goods in transit irrespective of the form of transport ([CEIOPS Final Advice - Technical Provisions Segmentation](https://register.eiopa.europa.eu/CEIOPS-Archive/Documents/Advices/CEIOPS-L2-Final-Advice-Technical-Provisions-Segmentation.pdf#page=10)). Hull, cargo and marine liability all fall in this one Solvency II line, so the class-of-business split in the request is finer than the regulatory one.

### US statutory reporting
The NAIC publishes the annual statement instructions that define statutory lines of business, including Ocean Marine ([Publications - NAIC](https://content.naic.org/publications)). The exact line reference was not extracted in this session. NAIC defines the loss ratio as the percentage of incurred losses to earned premiums ([Glossary of Insurance Terms - NAIC](https://content.naic.org/glossary-insurance-terms)).

### IFRS 17
IFRS 17 groups insurance contracts into portfolios and annual cohorts (contracts issued more than one year apart are not grouped together) ([IFRS 17 Insurance Contracts - IFRS](https://www.ifrs.org/issued-standards/list-of-standards/ifrs-17-insurance-contracts/)). An underwriting-year loss ratio is broadly aligned with annual cohorts, but IFRS 17 profit recognition is not a loss ratio and is out of scope.

### Privacy
The tables hold client, insured and claimant names (`raw.client_party.party_name`, `raw.pas_policy.insured_name`, `published.loss_claims.claimant_name`). They are synthetic here, but a production build should treat them as personal or commercially sensitive data and keep them out of Genie example answers unless needed. No specific privacy regulation was researched (budget spent on terminology and KPIs, per the skill's rule for synthetic datasets).

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Year of account by inception | raw.pas_policy.inception, raw.eclipse_loss.PolicyInception | underwriting_year dimension |
| Solvency II MAT line covers all three classes | raw.eclipse_loss.ClassOfBusiness, raw.pas_policy.risk_covered | class of business dimension (finer than regulatory line) |
| Synthetic data | all source table comments | no regulatory filing; page note |
| Names are sensitive in production | raw.client_party.party_name, raw.pas_policy.insured_name, client_name, published.loss_claims.claimant_name | exclude from published KPIs where not needed |

## Open questions
* Whether any downstream user reports these ratios to Lloyd's or a regulator (would require their exact definitions, including IBNR).
* Whether client names may appear in Genie answers.

## Sources
1. [Underwriting Year Accounts - Lloyd's](https://www.lloyds.com/market-resources/requirements-and-standards/lloyds-requirements-of-the-council/operating-at-lloyds/syndicate-accounting/underwriting-year-accounts) — Lloyd's
2. [Lloyd's Statistics - Lloyd's](https://www.lloyds.com/market-resources/insights-hub/statistics) — Lloyd's
3. [Performance Oversight - Lloyd's](https://www.lloyds.com/news-and-insights/data-and-research/market-data/performance-oversight) — Lloyd's
4. [Commission Delegated Regulation (EU) 2015/35](https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX%3A32015R0035#page=227) — European Commission, 2014
5. [CEIOPS Final Advice - Technical Provisions Segmentation](https://register.eiopa.europa.eu/CEIOPS-Archive/Documents/Advices/CEIOPS-L2-Final-Advice-Technical-Provisions-Segmentation.pdf#page=10) — CEIOPS/EIOPA
6. [Publications - NAIC](https://content.naic.org/publications) — NAIC
7. [Glossary of Insurance Terms - NAIC](https://content.naic.org/glossary-insurance-terms) — NAIC
8. [IFRS 17 Insurance Contracts - IFRS](https://www.ifrs.org/issued-standards/list-of-standards/ifrs-17-insurance-contracts/) — IFRS Foundation
