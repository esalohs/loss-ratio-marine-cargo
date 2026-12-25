# 04 Benchmarks — marine_cargo_loss_ratio

## Summary
The main public benchmark source for marine loss ratios is IUMI (International Union of Marine Insurance), which publishes underwriting-year gross loss ratios for cargo and hull by region. IUMI's loss ratio is paid plus outstanding over gross premium, and IUMI notes that 100% is not technical break-even because acquisition, capital and management costs are excluded ([Global Marine Insurance Report 2024 - IUMI](https://iumi.com/wp-content/uploads/2025/10/Global_Marine_Insurance_Report_2024.pdf#page=30)). These benchmarks use written (gross) premium, not earned premium, and include recoveries treatment that may differ, so they are directional only against this project's KPI. No public marine liability or P&I loss ratio benchmark was found.

## Findings

### Benchmark table
| kpi | value_or_range | tier | as_of | source |
|---|---|---|---|---|
| Cargo loss ratio, USA | 69% | market, underwriting year 2024 | IUMI report 2025 | [Global Marine Insurance Report 2024 - IUMI](https://iumi.com/wp-content/uploads/2025/10/Global_Marine_Insurance_Report_2024.pdf#page=22) |
| Cargo loss ratio, USA | 46% | market, 2023 | IUMI report 2025 | [Global Marine Insurance Report 2024 - IUMI](https://iumi.com/wp-content/uploads/2025/10/Global_Marine_Insurance_Report_2024.pdf#page=22) |
| Cargo loss ratio, USA | 53% | market, 2022 | IUMI report 2025 | [Global Marine Insurance Report 2024 - IUMI](https://iumi.com/wp-content/uploads/2025/10/Global_Marine_Insurance_Report_2024.pdf#page=22) |
| Cargo loss ratio, Latin America | 44% to 46% | market, 2022-2024 | IUMI report 2025 | [Global Marine Insurance Report 2024 - IUMI](https://iumi.com/wp-content/uploads/2025/10/Global_Marine_Insurance_Report_2024.pdf#page=22) |
| Cargo loss ratio, Europe | about 40% | market, 2025 | 2026-09-22 | [Marine cargo insurance market continues to soften, reports IUMI](https://iumi.com/news/press-release/marine-cargo-insurance-market-continues-to-soften-reports-iumi/) |
| Cargo loss ratio, USA | about 40% | market, 2025 | 2026-09-22 | [Marine cargo insurance market continues to soften, reports IUMI](https://iumi.com/news/press-release/marine-cargo-insurance-market-continues-to-soften-reports-iumi/) |
| Cargo loss ratio, Asia | just below 70% | market, 2025 | 2026-09-22 | [Marine cargo insurance market continues to soften, reports IUMI](https://iumi.com/news/press-release/marine-cargo-insurance-market-continues-to-soften-reports-iumi/) |
| Hull gross loss ratio, Europe, first development year | about 38% to 52% (underwriting years 2018-2024, read from chart) | market | IUMI report 2025 | [Global Marine Insurance Report 2024 - IUMI](https://iumi.com/wp-content/uploads/2025/10/Global_Marine_Insurance_Report_2024.pdf#page=29) |
| Hull gross loss ratio, Europe, ultimate | 58% to 88% (underwriting years 2015-2024); 61% (2021), 63% (2022), 64% (2023), 66% (2024) | market | IUMI report 2025 | [Global Marine Insurance Report 2024 - IUMI](https://iumi.com/wp-content/uploads/2025/10/Global_Marine_Insurance_Report_2024.pdf#page=29) |
| Marine liability / P&I loss ratio | not found | - | - | [Global Marine Insurance Report 2026 - IUMI](https://iumi.com/statistics/global-marine-insurance-report-2026-2/) (line covered, no public figure found) |
| Technical break-even gross loss ratio | below 100% (exact level not published) | - | IUMI report 2025 | [Global Marine Insurance Report 2024 - IUMI](https://iumi.com/wp-content/uploads/2025/10/Global_Marine_Insurance_Report_2024.pdf#page=30) |
| Median / top-quartile carrier loss ratio | not found | - | - | - |

### Development pattern
The European hull triangle shows underwriting years rising from roughly 40-50% in the first development year to 55-89% by year five ([Global Marine Insurance Report 2024 - IUMI](https://iumi.com/wp-content/uploads/2025/10/Global_Marine_Insurance_Report_2024.pdf#page=29)), which is the reason the owner asks to mark recent underwriting years as immature. IUMI says the youngest underwriting years are estimates derived from historical development patterns ([IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=42)). IUMI's statistics include underwriting-year loss ratios for major European markets and US data since 2021 ([IUMI Stats 2024](https://iumi.com/wp-content/uploads/2024/12/IUMI-Stats-Report-2024.pdf#page=36)).

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| IUMI basis = (paid + outstanding) / gross premium | published.claims_stats_policy_summary (incurred_usd, gross_premium_usd, loss_ratio) | comparison measure (Written-Premium Loss Ratio) |
| Development by underwriting year | raw.pas_policy.inception, raw.eclipse_loss.MovementDate | immaturity flag |
| Class benchmarks | raw.eclipse_loss.ClassOfBusiness | page note per class |

## Open questions
* Hull triangle values were read from a chart by the search tool; confirm against the IUMI PDF before quoting them to users.
* The synthetic data will not resemble market values; benchmarks are context only, not acceptance thresholds.

## Sources
1. [Global Marine Insurance Report 2024 - IUMI](https://iumi.com/wp-content/uploads/2025/10/Global_Marine_Insurance_Report_2024.pdf#page=22) — IUMI, October 2025 (pages 22, 29, 30)
2. [Marine cargo insurance market continues to soften, reports IUMI](https://iumi.com/news/press-release/marine-cargo-insurance-market-continues-to-soften-reports-iumi/) — IUMI, 2026-09-22
3. [IUMI Stats 2024](https://iumi.com/wp-content/uploads/2024/12/IUMI-Stats-Report-2024.pdf#page=36) — IUMI, December 2024
4. [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=42) — IUMI, February 2026
5. [Global Marine Insurance Report 2026 - IUMI](https://iumi.com/statistics/global-marine-insurance-report-2026-2/) — IUMI, 2026
