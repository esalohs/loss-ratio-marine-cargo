# Proposed Source Scope — loss_ratio_marine_cargo

Session 20 (wave d1), run 38903460339659, 2026-12-22. Gate 1 asks the owners to confirm this list.

**Request** (`docs/plans/de_sources.json`): marine cargo loss ratio by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD; general average claims tracked separately.

**Inputs:** the 15 tables in `docs/inputs_report.md`. Pinned answers: `reviews/decisions.yaml` does not exist yet, so no `source_table_scope` is pinned and every table is proposed here.

**Method:** read-only SQL only. Column counts and types from `crb_we_di_dev.information_schema.columns`; table type and last modified from `information_schema.tables.last_altered`; row counts with `count(*)`; candidate keys are columns (or column sets) where `count(distinct ...) = count(*)` with no nulls; date ranges with `min`/`max`. No row-level values from name or free-text columns were read or recorded (only aggregate counts).

**Layer** is taken from the schema (`raw`, `transform`, `published`) and the name prefix (`stg__` = staged, `int__` = intermediate). In the source environment `published` also holds report outputs and test metadata; they are marked `published (report)` or `published (test metadata)`.

## Claims and policy sources

Schemas `crb_we_di_dev.raw`, `crb_we_di_dev.transform`, `crb_we_di_dev.published`. All tables last modified 2026-12-20.

| table | layer | rows | keys | recommended | reason |
|---|---|---|---|---|---|
| `crb_we_di_dev.transform.stg__eclipse_loss` | staged (MV, 52 cols) | 4,471 | `LossId`; `LossKey` | include | Finest claim movement grain with paid, outstanding, incurred, fees and recovery measures in original currency (`CurrencyCode`: USD, GBP, EUR), plus the derived `interest` column that separates general average (1,342 rows), cargo and expenses. Needed for GA tracking and recoveries. Supersedes `raw.eclipse_loss` |
| `crb_we_di_dev.transform.int__eclipse_claims_rebuilt` | intermediate (MV, 14 cols) | 670 | (`BrokerClaimNumber`, `CurrencyCode`, `interest`) | include | Claim x currency x interest roll-up (224 claim-currency pairs; 223 general average, 223 cargo, 224 expenses rows) with paid indemnity, fees and outstanding; the only aggregated layer that keeps general average separate. Candidate input for the GA split; d2 to confirm it reproduces from `stg__eclipse_loss` |
| `crb_we_di_dev.transform.int__eclipse_participations_rebuilt` | intermediate (MV, 10 cols) | 447 | `part_id` | exclude | Same 447-row claim x currency grain as `published.loss_claims_financial_detail`, without an interest split; duplicate of the better (published) layer |
| `crb_we_di_dev.published.loss_claims` | published (MV, 24 cols) | 223 | `claim_id`; `claim_key`; `loss_id`; `carrier_claim_number`; `broker_claim_number` | include | Claim dimension: links claim to policy (`claim_policy_id`) and client (`client_party_id`, 43 distinct, no nulls), accident and close dates, status. All rows are marine cargo (`claim_scope_code` MARINE_CARGO) |
| `crb_we_di_dev.published.loss_claims_financial_detail` | published (MV, 28 cols) | 447 | `loss_claims_financial_detail_id`; `loss_claims_financial_detail_key`; `claim_movement_settlement_id`; `claim_party_role_relationship_id` | include | Curated incurred, paid, outstanding and recovered totals per claim and currency (224 claim-currency pairs), all `is_current`, valued as of 2026-12-20. Gross loss measures in original currency. No interest column, so GA must come from the transform layer |
| `crb_we_di_dev.published.claim_policy` | published (MV, 8 cols) | 219 | `claim_policy_id`; `claim_policy_key`; `pas_policy_id`; `policy_number` | include | Bridge from claims to the policy admin system (`pas_policy_id`) with policy effective and expiration dates (2021-01-01 to 2026-12-31), needed for underwriting year |
| `crb_we_di_dev.raw.pas_policy` | raw (10 cols) | 219 | `policy_id`; `policy_number` | include | Only source of written premium (`gross_premium`, no nulls) for the loss ratio denominator, with inception (6 underwriting years, 2021-2026) and currency (all USD). No curated premium table exists other than the USD-only report summary |
| `crb_we_di_dev.raw.fx_rates` | raw (4 cols) | 30,312 | (`currency_code`, `rate_type`, `effective_date`) | include | Needed for USD conversion: 3 currencies, 4 rate types (ECLIPSE, CLOSE, CRRNT, AVG), daily 2020-01-01 to 2026-11-30 |
| `crb_we_di_dev.raw.client_party` | raw (4 cols) | 48 | `party_id`; `party_name` | include | Client dimension for the client breakdown (`party_id`, `global_party_id`; 3 rows flagged broker office). No curated client table exists |
| `crb_we_di_dev.raw.eclipse_loss` | raw (47 cols) | 4,553 | `LossId`; `LossKey` | exclude | Duplicate of `transform.stg__eclipse_loss`, which has every raw column plus `interest` and lineage. Raw has 82 rows (by `LossId`) that staging does not; d2 to explain the filter (see open questions) |
| `crb_we_di_dev.published.claims_stats_policy_summary` | published (report) (MV, 15 cols) | 219 | `policy_number` | exclude | Derived report output: policy-grain USD-only paid, outstanding, incurred, premium and a precomputed loss ratio (fx type ECLIPSE, valuation 2026-12-20). Not a source; useful as a cross-check for Gate 2 |
| `crb_we_di_dev.published.claims_stats_claim_lines` | published (report) (MV, 18 cols) | 449 | (`broker_claim_number`, `currency_code`, `interest`, `kind`) | exclude | Derived report output at claim line grain. Its `interest` shows only 1 general average row against 1,342 GA rows in staging, so it cannot support GA tracking; superseded by the transform and published claim tables |
| `crb_we_di_dev.published.contract_check_results` | published (test metadata) (6 cols) | 54 | (`run_id`, `table_name`, `check_name`) | exclude | Data contract check log of the source pipeline; no business measures or dimensions |
| `crb_we_di_dev.published.test_results` | published (test metadata) (8 cols) | 2,007 | (`run_id`, `category`, `scenario`, `check_name`) | exclude | Test run log of the source pipeline; no business measures or dimensions |
| `crb_we_di_dev.published.report_parse_results` | published (test metadata) (5 cols) | 4 | `scenario`; `input_hash`; `pdf_path` | exclude | Parsed-report test artefacts (4 rows); not business data |

Summary: 8 include, 7 exclude, 15 tables.

**Duplicates across layers**

* `raw.eclipse_loss` -> `transform.stg__eclipse_loss` (staging chosen; 82-row difference to explain).
* `transform.int__eclipse_participations_rebuilt` and `published.loss_claims_financial_detail` share the 447-row claim x currency grain (published chosen).
* `published.claims_stats_claim_lines` and `transform.int__eclipse_claims_rebuilt` are both claim x currency x interest views; the report drops almost all general average rows (intermediate chosen).

## Open questions

1. **Conveyance.** No table has a conveyance or mode-of-transport column. In `raw.eclipse_loss` `ClaimDescription` and `published.loss_claims` `description` the only transport keyword found is "container" (4,539 of 4,553 and 222 of 223 rows); none of vessel, ship, sea, ocean, air, road, truck, rail or barge appear. `pas_policy.risk_covered` has one value for all policies. Which source or rule gives conveyance?
2. **Net of recoveries.** Every recovery measure is zero: `RecoverySalvage`, `RecoverySubrogation`, `RecoveryIndemnity`, `RecoveryEstimated` in `raw.eclipse_loss` (0 of 4,553 rows non-zero) and `recovered_total` in `loss_claims_financial_detail` (0 of 447). Is net equal to gross for this book, or is there another recoveries source?
3. **USD rate type.** `fx_rates` has four rate types (ECLIPSE, CLOSE, CRRNT, AVG); the existing report uses ECLIPSE. Which one, and at which date (movement date, valuation date)? Rates end 2026-11-30, before the control `as_of` 2026-12-20.
4. **Underwriting year.** Proposed as the policy inception year (`pas_policy.inception`, `claim_policy.policy_effective_date`). Claims cover policies incepting 2021-2025; premium covers 2021-2026. Confirm the definition.
5. **Raw vs staging gap.** 82 `raw.eclipse_loss` rows are not in `stg__eclipse_loss`. d2 should confirm the staging filter (e.g. dedup or inactive movements) before staging is the only claim movement input.
6. **Client identifier.** Claims carry 43 distinct clients (`GlobalClientId` in Eclipse, `client_party_id` in `loss_claims`) while `pas_policy` has 4 distinct client names. The control is keyed by a numeric client id; sessions 21/22 should prove which identifier matches it and how premium is attributed to clients.
7. **Premium currency.** All `pas_policy` premium is in USD, while claims are in USD, GBP and EUR. Loss ratio "in original currency" therefore needs a rule for comparing non-USD claims to USD premium.
