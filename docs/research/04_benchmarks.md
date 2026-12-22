# 04 Benchmarks — marine_cargo_loss_ratio

## Summary
The main public benchmark for cargo loss ratios is IUMI's annual statistics. IUMI reports global cargo premium of USD 22.64bn for 2024 and loss ratios improving for the sixth year in a row ([Annual "Stats Report" published by IUMI | IUMI](https://iumi.com/news/press-release/annual-stats-report-published-by-iumi/)). Regional underwriting-year loss ratios sit mostly in the 40-55% range, with the US around 70% ([IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf)). These are market gross figures on IUMI's own basis; a single client portfolio will vary widely and should not be judged against them without matching the basis (gross or net of recoveries, earned premium, IBNR included). The newest IUMI report covers 2025 data ([Global Marine Insurance Report 2026 | IUMI](https://iumi.com/statistics/global-marine-insurance-report-2026-2/)), but its cargo figures were not extracted in this session.

## Findings

### Benchmark table
| kpi | value_or_range | tier | as_of | source |
|---|---|---|---|---|
| Global cargo premium | USD 22.64bn (+1.6% year on year) | market total | 2024 | [Annual "Stats Report" published by IUMI \| IUMI](https://iumi.com/news/press-release/annual-stats-report-published-by-iumi/) |
| Cargo ultimate loss ratio, Europe | about 50% (about 46% reported) | regional market, underwriting year | underwriting year 2024 | [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf) |
| Cargo ultimate loss ratio, Europe | about 74% | regional market, underwriting year | underwriting year 2015 | [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf) |
| Cargo loss ratio, Latin America | 40-50% over seven years; about 72% paid basis in 2024 | regional market | 2018-2024 | [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf) |
| Cargo loss ratio, Asia | about 45% rising to about 55% | regional market | last three underwriting years to 2024 | [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf) |
| Cargo loss ratio, United States | about 70% | regional market | 2024 | [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf) |
| Lloyd's Marine, Aviation and Energy accident year ratio | 92.2% (2025), 88.9% (2024) | market class, combined measure (not a cargo loss ratio) | 2025 | [Lloyd's Annual Report 2025](https://assets.lloyds.com/media-651c0e64-c1d0-4f97-90f7-883c69fe2ef2/bbcf0d56-4d47-4bbf-b848-176069bc1c64/2025%20Lloyd%27s%20Annual%20Report%20%281%29.pdf) |
| Cargo loss ratio, median and top quartile (insurer level) | not found | insurer peer group | n/a | n/a |
| General average share of cargo incurred | not found | n/a | n/a | n/a |
| Net-of-recoveries cargo loss ratio | not found | n/a | n/a | n/a |
| NAIC Ocean Marine loss ratio, class total | not found (line exists; total not extracted) | US statutory | 2021 | [Property and Casualty Insurance Industry](https://content.naic.org/sites/default/files/MSR-PB%202021.pdf) |

### Notes on use
* Lloyd's publishes loss ratios by class of business and year of account in its Market Profile ([Lloyd's Statistics - Lloyd's](https://www.lloyds.com/market-resources/insights-hub/statistics)); a cargo-only figure was not extracted.
* IUMI Europe figures include an IBNR adjustment to reach the ultimate ratio ([IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf)); a build that excludes IBNR will read lower on immature years.

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Regional loss ratio ranges | Loss Ratio measures by underwriting year | context in Pages; sense check, not a target |
| Existing published loss ratio | `published.claims_stats_policy_summary.loss_ratio` | cross-check of the build's ratio |

## Open questions
* Does the business want any benchmark shown in Pages or Genie answers, and on which basis?

## Sources
1. [Annual "Stats Report" published by IUMI | IUMI](https://iumi.com/news/press-release/annual-stats-report-published-by-iumi/) — IUMI
2. [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf) — IUMI
3. [Global Marine Insurance Report 2026 | IUMI](https://iumi.com/statistics/global-marine-insurance-report-2026-2/) — IUMI, September 2026
4. [Lloyd's Statistics - Lloyd's](https://www.lloyds.com/market-resources/insights-hub/statistics) — Lloyd's
5. [Lloyd's Annual Report 2025](https://assets.lloyds.com/media-651c0e64-c1d0-4f97-90f7-883c69fe2ef2/bbcf0d56-4d47-4bbf-b848-176069bc1c64/2025%20Lloyd%27s%20Annual%20Report%20%281%29.pdf) — Lloyd's
6. [Property and Casualty Insurance Industry](https://content.naic.org/sites/default/files/MSR-PB%202021.pdf) — NAIC, 2021
