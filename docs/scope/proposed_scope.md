# Proposed source scope — loss_ratio_marine_cargo

Session 20 (wave d1), run 909590391155733, 2026-12-25. Gate 1 asks the owners to confirm this list.

**Request:** gross incurred loss ratio for the marine portfolio by underwriting year and class of business (hull and machinery, cargo, marine liability), with a total per year and for the portfolio, showing earned premium, paid losses, outstanding reserves, recoveries, incurred losses, claim count and loss ratio, plus a list of excluded records with the reason.

**Method:** read-only SQL on serverless. Columns and table type come from `crb_we_di_dev.information_schema`. Last modified is `information_schema.tables.last_altered`. Rows = `COUNT(*)`. Keys = columns (or column sets) where `COUNT(DISTINCT ...) = COUNT(*)` and the column is never null, checked by query. Date ranges = `MIN`/`MAX`. No row-level values from sensitive columns (names, descriptions, locations) were read. `reviews/decisions.yaml` does not exist, so no earlier `source_table_scope` answer is pinned. Pipeline-internal tables (`__materialization_*`, `event_log_*`) were skipped as the plan says; they are not in `docs/inputs_report.md`.

## System: Claims and policy sources (crb_we_di_dev.raw, .transform, .published)

| table | layer | rows | keys | recommended | reason |
|---|---|---|---|---|---|
| crb_we_di_dev.raw.pas_policy | raw (PAS policy) | 219 | `policy_id`; `policy_number` | include | The only table with policy-level `gross_premium` (premium measure) and `inception` (underwriting year), plus `currency_code` and `hereto_share_pct`. No curated table carries premium in native currency |
| crb_we_di_dev.published.claim_policy | published | 219 | `claim_policy_id`; `claim_policy_key`; `pas_policy_id`; `policy_number` | include | Policy register (including nil-claim years) that links `loss_claims.claim_policy_id` to the PAS policy (`pas_policy_id`). Needed so policies with no claims still get premium and a loss ratio of 0 |
| crb_we_di_dev.published.loss_claims | published | 223 | `claim_id`; `claim_key`; `loss_id`; `carrier_claim_number`; `broker_claim_number` | include | Claim grain: claim count, `claim_policy_id`, `client_party_id` (control key `client_id`), `coverage_type` (class of business), `claim_status_code`, `accident_date`, `is_inconsistent` (exclusion flag) |
| crb_we_di_dev.published.loss_claims_financial_detail | published | 447 | `loss_claims_financial_detail_id`; `loss_claims_financial_detail_key`; `claim_movement_settlement_id`; `claim_party_role_relationship_id`; (`claim_id`, `currency_code`, `claim_party_role_relationship_id`) | include | Most curated financials in native currency: paid, outstanding, recovered and incurred (claim/medical/expense/total), `is_current`, `is_inconsistent`, `valued_as_of`. Main source for paid, outstanding, recoveries and incurred, and for reconciling to the control |
| crb_we_di_dev.raw.client_party | raw | 48 | `party_id`; `party_name` | include | Client dimension for `loss_claims.client_party_id` (`is_broker_office` flag); needed to map control `client_id` |
| crb_we_di_dev.raw.fx_rates | raw (reference) | 30312 | (`currency_code`, `rate_type`, `effective_date`) | include | Needed to put native-currency claims and premium in one currency for year and portfolio totals. 4 rate types (CRRNT, CLOSE, ECLIPSE, AVG), each with 7578 rows; `effective_date` runs from 2020-01-01 to 2026-11-30 |
| crb_we_di_dev.published.claims_stats_policy_summary | published (report-shaped) | 219 | `policy_number` | exclude | Report output (renewal sheet) in USD at one fixed `valuation_date` (2026-12-20) with a precomputed `loss_ratio`; no recoveries, no native currency. Overlaps with pas_policy + loss_claims_financial_detail. Useful as a cross-check in reconciliation, not as a source |
| crb_we_di_dev.published.claims_stats_claim_lines | published (report-shaped) | 449 | (`policy_number`, `broker_claim_number`, `interest`, `kind`, `currency_code`) | exclude | Report-ready settled/outstanding lines by interest and kind; duplicates loss_claims_financial_detail in a report shape with no recoveries and no claim id |
| crb_we_di_dev.published.contract_check_results | published (pipeline evidence) | 54 | (`run_id`, `table_name`, `check_name`) | exclude | Contract/data-quality check results of the source pipeline; no business measures |
| crb_we_di_dev.published.test_results | published (pipeline evidence) | 2007 | (`run_id`, `category`, `scenario`, `check_name`) | exclude | Test and benchmark evidence of the source pipeline; no business measures |
| crb_we_di_dev.published.report_parse_results | published (pipeline cache) | 4 | `scenario`; `input_hash`; `pdf_path` | exclude | Cached `ai_parse_document` output; no business measures |
| crb_we_di_dev.raw.eclipse_loss | raw (Eclipse) | 4553 | `LossId`; `LossKey` | exclude | Raw Eclipse movements; the same data is already cleaned in stg__eclipse_loss and in the published loss_claims / loss_claims_financial_detail. Keep as lineage reference only. Note: it is the only source of `ClassOfBusiness`, `RiskCode` and the four `Recovery*` columns at movement grain |
| crb_we_di_dev.transform.stg__eclipse_loss | staged | 4471 | `LossId`; `LossKey` | exclude | Staged copy of eclipse_loss with short-form duplicates removed (82 fewer rows than raw); the published layer is built from it and is preferred |
| crb_we_di_dev.transform.int__eclipse_claims_rebuilt | intermediate | 670 | (`PolicyNumber`, `BrokerClaimNumber`, `CurrencyCode`, `interest`) | exclude | Interest-level rebuild at `current_date()` that feeds the report tables; it has no recoveries and duplicates the published financials |
| crb_we_di_dev.transform.int__eclipse_participations_rebuilt | intermediate | 447 | `part_id` | exclude | Participation-level rebuild; same grain and row count (447) as loss_claims_financial_detail, which is the curated version |

Totals: 15 tables (the same 15 as `docs/inputs_report.md`); 6 include, 9 exclude.

### Profile details (from queries)

| table | type | columns | last modified (UTC) | date columns and range | all-null columns |
|---|---|---|---|---|---|
| raw.pas_policy | MANAGED | 10 | 2026-12-20 16:33:47 | inception 2021-01-01..2026-01-01; expiration 2021-12-31..2026-12-31 | none |
| published.claim_policy | MATERIALIZED_VIEW | 8 | 2026-12-20 14:43:49 | policy_effective_date 2021-01-01..2026-01-01; policy_expiration_date 2021-12-31..2026-12-31; etl_updated_date 2026-12-20 | none |
| published.loss_claims | MATERIALIZED_VIEW | 24 | 2026-12-20 14:43:57 | accident_date 2021-02-15..2025-02-15; close_date 2021-05-15..2026-01-15; etl_updated_date 2026-12-20 | claimant_name, litigation_description, error_details |
| published.loss_claims_financial_detail | MATERIALIZED_VIEW | 28 | 2026-12-20 14:44:05 | valued_as_of 2026-12-20; etl_updated_date 2026-12-20 | none |
| raw.client_party | MANAGED | 4 | 2026-12-20 19:47:20 | none | none |
| raw.fx_rates | MANAGED | 4 | 2026-12-20 16:28:21 | effective_date 2020-01-01..2026-11-30 | none |
| published.claims_stats_policy_summary | MATERIALIZED_VIEW | 15 | 2026-12-20 14:44:02 | policy_inception 2021-01-01..2026-01-01; policy_expiration 2021-12-31..2026-12-31; valuation_date 2026-12-20 | none |
| published.claims_stats_claim_lines | MATERIALIZED_VIEW | 18 | 2026-12-20 14:44:02 | policy_inception 2021-01-01..2025-01-01; policy_expiration 2021-12-31..2025-12-31; loss_date 2021-02-15..2025-02-15 | none |
| published.contract_check_results | MANAGED | 6 | 2026-12-20 19:52:15 | checked_at 2026-12-20 | none |
| published.test_results | MANAGED | 8 | 2026-12-20 19:47:28 | tested_at 2026-12-20 | none |
| published.report_parse_results | MANAGED | 5 | 2026-12-20 16:33:40 | parsed_at 2026-12-20 | none |
| raw.eclipse_loss | MANAGED | 47 | 2026-12-20 16:28:18 | PolicyInception 2021-01-01..2025-01-01; IncidentDate 2021-02-15..2025-02-15; DateClaimOpened 2021-02-20..2025-02-20; MovementDate 2021-03-01..2026-01-15; ActualSettlementDate 2021-03-01..2026-01-15 | IncidentEndDate, CATStartdate, CATEnddate, lloydscatastrophecode, Error_Details |
| transform.stg__eclipse_loss | MATERIALIZED_VIEW | 52 | 2026-12-20 14:43:49 | same ranges as raw.eclipse_loss | same as raw.eclipse_loss |
| transform.int__eclipse_claims_rebuilt | MATERIALIZED_VIEW | 14 | 2026-12-20 14:44:02 | PolicyInception 2021-01-01..2025-01-01; IncidentDate 2021-02-15..2025-02-15 | none |
| transform.int__eclipse_participations_rebuilt | MATERIALIZED_VIEW | 10 | 2026-12-20 14:44:01 | movement_date 2021-05-15..2026-01-15 | none |

Other facts from queries:
* PAS policies by inception year: 2021: 42, 2022: 43, 2023: 44, 2024: 44, 2025: 44, 2026: 2.
* raw.eclipse_loss has 209 distinct `PolicyNumber` and 227 distinct `BrokerClaimNumber`; `IsActive` is true on 465 rows and false on 4088; `ConsistencyGrade` is `High` on all 4553 rows; `ParticipationType` is UW 2280, Consortium 1141, Pool 1132.
* In `loss_claims_financial_detail`, `incurred_total` and `paid_total` are also unique across the 447 rows. This is a property of the synthetic data, not a key.
* All tables are commented "Synthetic test data. DRAFT — pending Eclipse/data-team confirmation of the documented rules."

## Open questions

1. **Class of business.** The request asks for hull and machinery, cargo and marine liability, but the data has only one class: `raw.eclipse_loss.ClassOfBusiness` = `Marine Cargo` (4553/4553 rows), `RiskCode` = `V` (all rows), `loss_claims.coverage_type` = `Marine Cargo` (223/223) and `pas_policy.risk_covered` = `CARGO INTERNATIONAL` (219/219). No table has hull and machinery or marine liability. Should the report show cargo only, with the other two classes listed as having no data?
2. **Earned premium.** Only `pas_policy.gross_premium` exists (written, policy-level, and all 219 policies are in USD). Nothing in the sources gives earned premium. Should it be derived by pro-rata earning over `inception`..`expiration` to a valuation date, or should written premium be used and labelled as written?
3. **Recoveries.** Every recovery is 0: `raw.eclipse_loss` (sum of the 4 `Recovery*` columns is 0 on all 4553 rows) and `loss_claims_financial_detail.recovered_total` (0 on all 447 rows). Confirm that the column should be shown as 0 rather than missing, and whether gross incurred means before recoveries.
4. **Underwriting year.** Use the year of the policy inception date (`pas_policy.inception`)? The 2 policies incepting in 2026 have no claims in Eclipse (claim-side `PolicyInception` ends at 2025-01-01).
5. **Currency and FX.** Premium is USD but claims are stored in native currency (`loss_claims_financial_detail.currency_code`: USD 167, GBP 154, EUR 126 rows). For the year and portfolio totals, which `fx_rates.rate_type` and which date (valuation date or movement date)? `claims_stats_policy_summary` uses ECLIPSE rates on or before the valuation date. The control `client_incurred_claims` is in native currency (keys client_id, underwriting_year, currency_code).
6. **Exclusions.** Candidate exclusion rules for the "excluded records" list: `is_inconsistent` claims and financial rows, non-current participations (`is_current` = false), short-form duplicates already removed in staging (82 rows between raw and staged), and broker-office clients (`client_party.is_broker_office`). Confirm which apply.
