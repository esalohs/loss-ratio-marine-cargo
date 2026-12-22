# 03 Regulatory Context — marine_cargo_loss_ratio

## Summary
No regulator prescribes a cargo-only loss ratio formula. Cargo sits inside broader supervisory lines: Solvency II line 6 "marine, aviation and transport insurance", which covers loss of or damage to goods in transit irrespective of the form of transport ([Classes of Non-Life Insurance - European Insurance and Occupational Pensions Authority](https://www.eiopa.europa.eu/rulebook/solvency-ii-single-rulebook/article-2408_en)), and the NAIC "Ocean Marine" line in US statutory data ([Property and Casualty Insurance Industry](https://content.naic.org/sites/default/files/MSR-PB%202021.pdf)). In the Lloyd's market, cargo is separated by risk code and loss ratios are monitored by class of business against the syndicate business plan ([Performance Oversight - Lloyd's](https://www.lloyds.com/news-and-insights/data-and-research/market-data/performance-oversight)). Under IFRS 17 a loss ratio is a derived management measure rather than a prescribed line item ([IFRS - IFRS 17 Insurance Contracts](https://www.ifrs.org/issued-standards/list-of-standards/ifrs-17-insurance-contracts/)). General average is governed by contract (York-Antwerp Rules 2016), not by regulation.

## Findings

### Solvency II
* Commission Delegated Regulation (EU) 2015/35, Annex I, defines the lines of business ([DELEGATED REGULATION (EU) 2015/35 | European Insurance and Occupational Pensions Authority](https://www.eiopa.europa.eu/rulebook/solvency-ii-single-rulebook/delegated-regulation-eu-201535_en)). Marine, aviation and transport insurance covers "damage to or loss of goods in transit or baggage, irrespective of the form of transport" ([Classes of Non-Life Insurance - European Insurance and Occupational Pensions Authority](https://www.eiopa.europa.eu/rulebook/solvency-ii-single-rulebook/article-2408_en)). Supervisory loss figures for cargo are therefore reported together with hull and aviation.

### Lloyd's market reporting
* Business is classified by risk code; the guidance helps underwriters and brokers process and report business written at Lloyd's ([Risk codes - Lloyd's](https://www.lloyds.com/market-resources/underwriting/risk-codes)).
* Where a slip covers both hull and cargo, premium is split by risk code in the Performance Management Data Return ([PMDR Instructions](https://assets.lloyds.com/media/f52e9e3f-fc14-46b3-bfcd-6f73a9d442b0/pdf-performance-management-PMDR-Instructions.pdf)).
* Performance oversight plots loss ratios by syndicate class of business against the approved business plan and market data ([Performance Oversight - Lloyd's](https://www.lloyds.com/news-and-insights/data-and-research/market-data/performance-oversight)).
* Year of account allocates all premiums and claims of a contract to the year it was underwritten ([Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms)), which supports the request's underwriting-year basis.

### US statutory
* NAIC market share data has an "08 – Ocean Marine" line with a loss ratio of direct losses incurred over direct premiums earned ([Property and Casualty Insurance Industry](https://content.naic.org/sites/default/files/MSR-PB%202021.pdf)).

### Accounting
* IFRS 17 measures insurance contracts on current estimates of future cash flows and recognises profit as services are provided ([IFRS - IFRS 17 Insurance Contracts](https://www.ifrs.org/issued-standards/list-of-standards/ifrs-17-insurance-contracts/)). A management loss ratio built from claims and premium data, as here, is not an IFRS 17 disclosure.

### General average and recoveries (contract and statute)
* York-Antwerp Rules 2016 are the current version, with a technical correction in 2022 ([York-Antwerp Rules (YAR) - Comite Maritime International - CMI](https://comitemaritime.org/work/york-antwerp-rules-yar/); [York-Antwerp Rules 2016](https://comitemaritime.org/wp-content/uploads/2023/01/YAR-2016-English-with-Rule-XVII-correction-1.pdf)).
* Subrogation rights after payment are set by the Marine Insurance Act 1906, s.79 ([Marine Insurance Act 1906, s.79](https://www.legislation.gov.uk/ukpga/Edw7/6/41/section/79)).

### Privacy
* Source tables carry client and insured names (`raw.client_party.party_name`, `raw.pas_policy.insured_name`, `client_name`) and claimant names (`published.loss_claims.claimant_name`). These are commercial parties in most cargo books, but claimant names may identify individuals; no specific privacy rule was researched (budget spent on terminology and KPIs). The owner should confirm whether names may appear in Genie answers.

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Lloyd's risk code splits cargo from hull | `raw.eclipse_loss.RiskCode`, `ClassOfBusiness`; `raw.pas_policy.risk_covered` | filter to cargo business (values from EDA) |
| Year of account / underwriting year | policy inception columns | dimension |
| Solvency II line 6 groups cargo with hull and aviation | `ClassOfBusiness` | filter; do not compare with supervisory totals directly |
| Names of parties | `party_name`, `insured_name`, `client_name`, `claimant_name` | dimension; privacy check |

## Open questions
* Which risk codes or class of business values mark cargo business in these sources?
* May client, insured and claimant names be shown in Genie answers?

## Sources
1. [DELEGATED REGULATION (EU) 2015/35 | European Insurance and Occupational Pensions Authority](https://www.eiopa.europa.eu/rulebook/solvency-ii-single-rulebook/delegated-regulation-eu-201535_en) — EIOPA
2. [Classes of Non-Life Insurance - European Insurance and Occupational Pensions Authority](https://www.eiopa.europa.eu/rulebook/solvency-ii-single-rulebook/article-2408_en) — EIOPA
3. [Risk codes - Lloyd's](https://www.lloyds.com/market-resources/underwriting/risk-codes) — Lloyd's
4. [PMDR Instructions](https://assets.lloyds.com/media/f52e9e3f-fc14-46b3-bfcd-6f73a9d442b0/pdf-performance-management-PMDR-Instructions.pdf) — Lloyd's
5. [Performance Oversight - Lloyd's](https://www.lloyds.com/news-and-insights/data-and-research/market-data/performance-oversight) — Lloyd's
6. [Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms) — Lloyd's
7. [Property and Casualty Insurance Industry](https://content.naic.org/sites/default/files/MSR-PB%202021.pdf) — NAIC, 2021
8. [IFRS - IFRS 17 Insurance Contracts](https://www.ifrs.org/issued-standards/list-of-standards/ifrs-17-insurance-contracts/) — IFRS Foundation
9. [York-Antwerp Rules (YAR) - Comite Maritime International - CMI](https://comitemaritime.org/work/york-antwerp-rules-yar/) — CMI
10. [York-Antwerp Rules 2016](https://comitemaritime.org/wp-content/uploads/2023/01/YAR-2016-English-with-Rule-XVII-correction-1.pdf) — CMI (2016 text with the 2022 technical correction)
11. [Marine Insurance Act 1906, s.79](https://www.legislation.gov.uk/ukpga/Edw7/6/41/section/79) — legislation.gov.uk
