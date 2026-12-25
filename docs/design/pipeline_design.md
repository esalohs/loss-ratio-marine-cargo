# Pipeline design: loss_ratio_marine_cargo

Session 23 (wave d3), run 387068054440848, 2026-12-25. Gate 1 round 2 design: round 1 was approved (ethan.lee@databricks.com, 2026-12-25) with one answer that asks for a change (`valuation_date` = `claims_valuation_date`), which this version implements. Nothing is built until Gate 1 is signed off. Review sheet: `reviews/gate1-design/round-2/questions.yaml`; evidence: `reviews/gate1-design/round-2/README.md` (round 1: `reviews/gate1-design/round-1/`). Answers are recorded in `reviews/decisions.yaml`.

* Sources (6 tables, all system "Claims and policy sources"): `crb_we_di_dev.raw.pas_policy`, `crb_we_di_dev.published.claim_policy`, `crb_we_di_dev.published.loss_claims`, `crb_we_di_dev.published.loss_claims_financial_detail`, `crb_we_di_dev.raw.client_party`, `crb_we_di_dev.raw.fx_rates` (the include list of `docs/scope/proposed_scope.md`).
* Destination: catalog `crb_we_marine_uat`; transform schema `dev_ethan_lee_marine_cargo_transform`; published schema `dev_ethan_lee_marine_cargo_published` (`docs/plans/de_sources.json`). New outputs only; no existing table is overwritten.
* One Lakeflow Spark Declarative Pipeline (`de_pipeline`) writes both schemas. Transform tables are materialized views with expectations; rows failing a `drop` expectation go to `<table>_quarantine` in the transform schema with the failed rule name.
* Every expectation count below is the number of rows that fail it today (read-only test queries, 2026-12-25, in the round README section `data-quality-budget`). All are 0: the sources are already curated.
* Rules decided at Gate 1 round 1 are marked **[D: id]** (the decision id in `reviews/decisions.yaml`). Section [Gate 1 decisions](#gate-1-decisions) lists every answer and where the design applies it.

## Business rules (from the domain context)

| Rule | Design |
|---|---|
| Loss ratio = incurred losses / earned premium | `loss_ratio = incurred_usd / earned_premium_usd`; null when earned premium <= 0 |
| Incurred = paid + outstanding case reserves + allocated claims expenses - salvage and subrogation | `incurred_usd = paid_usd + outstanding_usd - recoveries_usd`. Source `paid_total` and `outstanding_total` already contain the expense components (`paid_expense`, `outstanding_expense`), so ACE is not added a second time **[D: ace_treatment]** |
| Exclude IBNR; gross of outward reinsurance, before brokerage | No IBNR, reinsurance or brokerage column exists in the sources; nothing to remove. Premium is `gross_premium` at 100% share (`hereto_share_pct` = 100 on all policies) |
| Underwriting year = year the policy incepted | `underwriting_year = year(pas_policy.inception)` for premium and claims **[D: underwriting_year_basis]** |
| Earning | Annual policies pro rata by day from inception to the valuation date, capped at expiry **[D: earned_premium_basis]**. Single-voyage and open-cover earning cannot be applied: no voyage dates or declarations exist; the owner answered proceed without them (all 219 policies are 1 January - 31 December terms) **[D: voyage_and_declaration_data]** |
| Valuation date | The claims valuation date: `valuation_date = max(valued_as_of)` over the current rows of `published.loss_claims_financial_detail` (2026-12-20 today, the same date as the control), not the pipeline run date. Premium, claims and the control are then on one date and a rerun gives the same ratio **[D: valuation_date]** (changed in round 2) |
| One fixed USD rate per currency | `t_fx_rate`: one rate per currency, rate type ECLIPSE, latest `effective_date` (2026-11-30). Rates are constant in the source (EUR 1.09, GBP 1.27, USD 1.00) **[D: fx_rate_type, precedent_seed_cargo_demo_currency_conversion]** |
| Aggregate to policy before joining | Claim financials are summed to `claim_policy_id` in `t_claim_financial` -> `policy_loss_ratio`, then joined to the one premium row per policy |
| Keep policies with no claims | Premium side drives the join (left join from policy); 10 nil-claim policies keep premium and get zero losses |
| Flag unmatched claims, loss dates outside the period, missing currencies, zero or negative earned premium | Expectations below (quarantine or flag column); every excluded row is listed in `published.excluded_records` |
| Totals = summed losses / summed premium | Year and portfolio rows in `loss_ratio_by_year_class` are recomputed from sums, never averaged |
| Immature years | `is_immature` = underwriting year >= year(valuation date) - 1 (2025 and 2026 at the 2026-12-20 valuation date) **[D: immature_years]** |
| Class of business | Only cargo exists (`risk_covered` = CARGO INTERNATIONAL, `coverage_type` = Marine Cargo on every row); mapped to `cargo`; cargo rows only. The table comments of `policy_loss_ratio` and `loss_ratio_by_year_class` say: "The source holds no hull and machinery or marine liability business; only marine cargo rows are published." **[D: class_of_business_rows]** |
| IBNR | Excluded (paid plus case reserves only); no IBNR amount exists **[D: precedent_seed_cargo_demo_ibnr_excluded]** |

## Transform tables (schema `dev_ethan_lee_marine_cargo_transform`)

### t_fx_rate
* Sources: `raw.fx_rates`.
* Grain / key: one row per `currency_code`.
* Rule: rate type ECLIPSE **[D: fx_rate_type]**; latest `effective_date` on or before the valuation date (2026-11-30 at the 2026-12-20 valuation date) (`QUALIFY row_number() ... = 1`). Columns: `currency_code`, `rate_to_usd`, `rate_type`, `effective_date`.
* Expectations:

| name | condition | action | fails today |
|---|---|---|---|
| fx_rate_positive | `rate_to_usd > 0` | fail | 0 |
| fx_one_rate_per_currency | one row per `currency_code` (checked in the pipeline as a count expectation) | fail | 0 |

* Quarantine: none (`fail` stops the update).

### t_policy
* Sources: `raw.pas_policy` left join `published.claim_policy` on `claim_policy.pas_policy_id = pas_policy.policy_id` (one_to_one, 0 orphans), join `t_fx_rate` on `currency_code`; cross join the valuation date `max(valued_as_of)` of `published.loss_claims_financial_detail` where `is_current` (one value, 2026-12-20, on all 447 current rows today) **[D: valuation_date]**.
* Grain / key: one row per PAS policy, `policy_id` (219 rows today). Also `policy_number`, `claim_policy_id`.
* Columns: `underwriting_year`, `inception`, `expiration`, `class_of_business` (`CARGO INTERNATIONAL` -> `cargo`), `currency_code`, `gross_premium` (native), `written_premium_usd`, `earned_fraction` = least(1, greatest(0, (datediff(least(valuation_date, expiration), inception) + 1) / (datediff(expiration, inception) + 1))), `earned_premium_usd`, `valuation_date` (the claims valuation date, not `current_date()`).
* Cleaning and dedup: none needed (`policy_id` unique and never null; dates match `claim_policy` on all 219 rows).
* Expectations:

| name | condition | action | fails today |
|---|---|---|---|
| policy_id_present | `policy_id IS NOT NULL` | fail | 0 |
| policy_period_valid | `inception IS NOT NULL AND expiration >= inception` | drop | 0 |
| policy_currency_present | `currency_code IS NOT NULL` | drop | 0 |
| policy_fx_rate_found | `rate_to_usd IS NOT NULL` | drop | 0 |
| policy_claim_link_present | `claim_policy_id IS NOT NULL` | warn | 0 |
| earned_premium_positive | `earned_premium_usd > 0` | warn (row kept, ratio null, listed as flagged) | 0 |
| valuation_date_present | `valuation_date IS NOT NULL` | fail | 0 |

* Quarantine: `t_policy_quarantine`.

### t_claim
* Sources: `published.loss_claims` join `published.claim_policy` on `claim_policy_id` (many_to_one, 0 orphans) and `t_policy` on `claim_policy_id`; left join `raw.client_party` on `client_party_id = party_id` (many_to_one, 0 orphans).
* Grain / key: one row per claim, `claim_id` (223 rows today).
* Columns: `claim_id`, `claim_policy_id`, `policy_id`, `underwriting_year` (from the policy, not the loss date), `class_of_business`, `client_party_id` (the control's `client_id`; never the global id), `claim_status_code`, `accident_date`, `close_date`, `loss_date_in_period` flag.
* Matching rule: claims attach to policies only through `claim_policy_id` -> `pas_policy_id`. Clients are keyed on `party_id`. The global id (`global_party_id`) is not used: 1001 maps to parties 1 and 101 and would duplicate rows (finding `global_party_id_fan_out`).
* Expectations:

| name | condition | action | fails today |
|---|---|---|---|
| claim_policy_matched | `policy_id IS NOT NULL` | drop | 0 |
| claim_consistent | `NOT is_inconsistent` | drop | 0 |
| claim_loss_date_in_period | `accident_date BETWEEN inception AND expiration` | warn (kept, flagged) **[D: loss_date_outside_period]** | 0 |
| claim_client_not_broker_office | `NOT coalesce(is_broker_office, false)` | warn | 0 |
| claim_client_found | `party_id IS NOT NULL` | warn | 0 |

* Quarantine: `t_claim_quarantine`.

### t_claim_financial
* Sources: `published.loss_claims_financial_detail` join `t_claim` on `claim_id` (many_to_one, at most 4 rows per claim), join `t_fx_rate` on `currency_code`.
* Grain / key: one row per financial position, `loss_claims_financial_detail_id` (447 rows today).
* Columns: `claim_id`, `policy_id`, `underwriting_year`, `client_party_id`, `currency_code`; native `paid`, `outstanding`, `recoveries` (`recovered_total`), `ace_incurred` (`incurred_expense`), `incurred` (`incurred_total - recovered_total`); the same five in USD at the fixed rate; `valued_as_of`.
* Expectations:

| name | condition | action | fails today |
|---|---|---|---|
| financial_claim_matched | `claim_id` found in `t_claim` | drop | 0 |
| financial_is_current | `is_current` | drop | 0 |
| financial_consistent | `NOT is_inconsistent` | drop | 0 |
| financial_currency_present | `currency_code IS NOT NULL AND trim(currency_code) <> ''` | drop | 0 |
| financial_fx_rate_found | `rate_to_usd IS NOT NULL` | drop | 0 |
| financial_incurred_identity | `abs(incurred_total - (paid_total + outstanding_total)) <= 0.005` | warn | 0 |
| financial_amounts_non_negative | `paid_total >= 0 AND outstanding_total >= 0` | warn | 0 |
| financial_valued_at_valuation_date | `valued_as_of = valuation_date` (a current row valued on an earlier date than the latest) | warn | 0 |

* Quarantine: `t_claim_financial_quarantine`.

## Published tables (schema `dev_ethan_lee_marine_cargo_published`)

### policy_loss_ratio
* Grain / key: one row per policy, `policy_id` (219 rows today, including 10 with no claims).
* Fed by: `t_policy` left join (`t_claim_financial` summed by `policy_id`) and (`t_claim` counted by `policy_id`).
* Dimensions: `policy_number`, `underwriting_year`, `class_of_business`, `inception`, `expiration`, `is_immature`, `valuation_date`.
* Measures (USD): `written_premium_usd`, `earned_premium_usd`, `paid_usd`, `outstanding_usd`, `recoveries_usd`, `ace_incurred_usd` (memo; already inside paid and outstanding), `incurred_usd`, `claim_count` (distinct claims, including the 1 claim with zero incurred **[D: claim_count_basis]**), `loss_ratio` (null when earned premium <= 0).

### loss_ratio_by_year_class
* Grain / key: (`row_type`, `underwriting_year`, `class_of_business`) with `row_type` in `class` | `year_total` | `portfolio_total` (rollup; `underwriting_year` null on the portfolio row, `class_of_business` null on total rows).
* Fed by: `policy_loss_ratio`.
* Measures: sums of the policy measures; `loss_ratio = sum(incurred_usd) / sum(earned_premium_usd)` (null when the sum <= 0); `policy_count`; `is_immature` on year rows.

### claim_financials
* Grain / key: one row per (`claim_id`, `currency_code`, `loss_claims_financial_detail_id`) = `t_claim_financial` row; published so Gate 2 can reconcile in native currency.
* Fed by: `t_claim_financial`.
* Dimensions: `client_party_id` (control `client_id`), `underwriting_year`, `currency_code`, `class_of_business`, `claim_status_code`. Measures: native and USD paid, outstanding, recoveries, incurred.

### excluded_records
* Grain / key: one row per (`source_table`, `record_id`, `rule`).
* Fed by: the three quarantine tables (rule = failed `drop` expectation) plus `warn` rows the request asks to list (loss date outside period, zero or negative earned premium, broker-office client).
* Columns: `source_table`, `record_id`, `policy_id`, `claim_id`, `underwriting_year`, `rule`, `action` (`excluded` | `flagged`), `reason` (plain-language). 0 rows today.

## Authoritative control: client_incurred_claims

* Control table `crb_we_marine_uat.dev_ethan_lee_marine_cargo_transform._control_client_incurred_claims` (43 PDF statements, 220 rows, extraction pass). Keys `client_id`, `underwriting_year`, `currency_code`; measures `incurred`, `paid`, `outstanding`; native currency; as of 2026-12-20; tolerance relative 0.001, absolute 1.0.
* Rule that reproduces it: `claim_financials` grouped by `cast(client_party_id as string)`, `cast(underwriting_year as string)`, `currency_code`, native amounts: `incurred` = sum(incurred), `paid` = sum(paid), `outstanding` = sum(outstanding), after the `drop` expectations above.
* Test query result (2026-12-25, README section `control-reproduction`): 220 control keys, 220 matched, 220 source keys (no extra keys); within tolerance on 220/220 for incurred, paid and outstanding. Totals: incurred 24,668,994 vs 24,668,994; paid 24,598,994 vs 24,598,994; outstanding 70,000 vs 70,000. By currency equal (EUR 1,225,526 / GBP 1,683,995 / USD 21,759,473 incurred). **Within tolerance.**
* Cross-check (not a control): `published.claims_stats_policy_summary` gives the same USD paid (25,158,570), outstanding (75,400), incurred (25,233,970), claims (223) and written premium (136,000,000) by underwriting year as the prototype of `loss_ratio_by_year_class`.

## Expected results today (prototype, USD, valuation date 2026-12-20)

| underwriting_year | policies | earned premium | paid | outstanding | recoveries | incurred | claims | loss ratio |
|---|---|---|---|---|---|---|---|---|
| 2021 | 42 | 45,500,000 | 21,085,658 | 0 | 0 | 21,085,658 | 43 | 0.4634 |
| 2022 | 43 | 22,000,000 | 770,771 | 0 | 0 | 770,771 | 43 | 0.0350 |
| 2023 | 44 | 22,500,000 | 1,057,959 | 0 | 0 | 1,057,959 | 45 | 0.0470 |
| 2024 | 44 | 22,500,000 | 1,393,095 | 75,400 | 0 | 1,468,495 | 46 | 0.0653 |
| 2025 | 44 | 22,500,000 | 851,086 | 0 | 0 | 851,086 | 46 | 0.0378 |
| 2026 | 2 | 969,863 | 0 | 0 | 0 | 0 | 0 | 0.0000 |
| Portfolio | 219 | 135,969,863 | 25,158,570 | 75,400 | 0 | 25,233,970 | 223 | 0.1856 |

All rows are class `cargo`. Rerun 2026-12-25 (run 387068054440848) with the valuation date taken from the financial rows (2026-12-20). Round 1 earned to the run date 2026-12-25 (2026: 983,562; portfolio 135,983,562); the change moves 13,699 of 2026 earned premium and no ratio at four decimals.

## Gate 1 decisions

Round 1 (`reviews/gate1-design/round-1/questions.yaml`), approved by ethan.lee@databricks.com on 2026-12-25. Recorded in `reviews/decisions.yaml` (round 1 entries, written by session 23 in run 387068054440848).

| decision | answer | where the design applies it |
|---|---|---|
| source_table_scope | the 6 recommended tables included, 9 excluded | Sources list at the top |
| exclusion_rules | 7 rules excluded, broker-office clients flagged only | `drop` / `warn` expectations of the transform tables; `excluded_records` |
| class_of_business_rows | cargo_only (note: the table comment must say the other classes have no data) | Business rules, Class of business; table comments |
| earned_premium_basis | pro_rata_daily_earned | `t_policy.earned_premium_usd` |
| valuation_date | **claims_valuation_date** (change requested) | `t_policy.valuation_date` = latest claims valuation date; expectations `valuation_date_present`, `financial_valued_at_valuation_date`; expected results. Resolution: done (round 2) |
| voyage_and_declaration_data | proceed_without | All policies earned pro rata over the policy period |
| fx_rate_type | eclipse | `t_fx_rate` |
| ace_treatment | already_in_totals | `incurred_usd` = paid + outstanding - recoveries |
| recoveries_display | show_zero | `recoveries_usd` published as recorded (0) |
| underwriting_year_basis | policy_inception_year | `underwriting_year` on every table |
| immature_years | latest_two_years | `is_immature` |
| loss_date_outside_period | keep_and_flag | `claim_loss_date_in_period` warn |
| claim_count_basis | all_claims | `claim_count` |
| global_party_id_fan_out | accept | clients keyed on `party_id`; no join on the global id |
| precedent_seed_cargo_demo_currency_conversion | change (one fixed ECLIPSE rate per currency) | `t_fx_rate` |
| precedent_seed_cargo_demo_ibnr_excluded | carry_over | no IBNR measure |
| precedents_carry_over | seed_cargo_demo/earned_premium_denominator | earned premium denominator |
| precedents_not_applicable | seed_cargo_demo/net_of_reinsurance | gross amounts only |
