# Pipeline design: loss_ratio_marine_cargo

Session 23 (wave d3), run 909590391155733, 2026-12-25. Gate 1 round 1 proposal: nothing is built until Gate 1 is signed off. Review sheet: `reviews/gate1-design/round-1/questions.yaml`; evidence: `reviews/gate1-design/round-1/README.md`.

* Sources (6 tables, all system "Claims and policy sources"): `crb_we_di_dev.raw.pas_policy`, `crb_we_di_dev.published.claim_policy`, `crb_we_di_dev.published.loss_claims`, `crb_we_di_dev.published.loss_claims_financial_detail`, `crb_we_di_dev.raw.client_party`, `crb_we_di_dev.raw.fx_rates` (the include list of `docs/scope/proposed_scope.md`).
* Destination: catalog `crb_we_marine_uat`; transform schema `dev_ethan_lee_marine_cargo_transform`; published schema `dev_ethan_lee_marine_cargo_published` (`docs/plans/de_sources.json`). New outputs only; no existing table is overwritten.
* One Lakeflow Spark Declarative Pipeline (`de_pipeline`) writes both schemas. Transform tables are materialized views with expectations; rows failing a `drop` expectation go to `<table>_quarantine` in the transform schema with the failed rule name.
* Every expectation count below is the number of rows that fail it today (read-only test queries, 2026-12-25, in the round README section `data-quality-budget`). All are 0: the sources are already curated.
* Defaults used where Gate 1 has a question (each marked **[Q: id]**). A different answer changes the design in another round.

## Business rules (from the domain context)

| Rule | Design |
|---|---|
| Loss ratio = incurred losses / earned premium | `loss_ratio = incurred_usd / earned_premium_usd`; null when earned premium <= 0 |
| Incurred = paid + outstanding case reserves + allocated claims expenses - salvage and subrogation | `incurred_usd = paid_usd + outstanding_usd - recoveries_usd`. Source `paid_total` and `outstanding_total` already contain the expense components (`paid_expense`, `outstanding_expense`), so ACE is not added a second time **[Q: ace_treatment]** |
| Exclude IBNR; gross of outward reinsurance, before brokerage | No IBNR, reinsurance or brokerage column exists in the sources; nothing to remove. Premium is `gross_premium` at 100% share (`hereto_share_pct` = 100 on all policies) |
| Underwriting year = year the policy incepted | `underwriting_year = year(pas_policy.inception)` for premium and claims **[Q: underwriting_year_basis]** |
| Earning | Annual policies pro rata by day from inception to the valuation date, capped at expiry **[Q: earned_premium_basis, valuation_date]**. Single-voyage and open-cover earning cannot be applied: no voyage dates or declarations exist (data gap `voyage_and_declaration_data`); all 219 policies are 1 January - 31 December terms |
| One fixed USD rate per currency | `t_fx_rate`: one rate per currency, rate type ECLIPSE, latest `effective_date` (2026-11-30). Rates are constant in the source (EUR 1.09, GBP 1.27, USD 1.00) **[Q: fx_rate_type]** |
| Aggregate to policy before joining | Claim financials are summed to `claim_policy_id` in `t_claim_financial` -> `policy_loss_ratio`, then joined to the one premium row per policy |
| Keep policies with no claims | Premium side drives the join (left join from policy); 10 nil-claim policies keep premium and get zero losses |
| Flag unmatched claims, loss dates outside the period, missing currencies, zero or negative earned premium | Expectations below (quarantine or flag column); every excluded row is listed in `published.excluded_records` |
| Totals = summed losses / summed premium | Year and portfolio rows in `loss_ratio_by_year_class` are recomputed from sums, never averaged |
| Immature years | `is_immature` = underwriting year >= year(valuation date) - 1 (2025 and 2026 today) **[Q: immature_years]** |
| Class of business | Only cargo exists (`risk_covered` = CARGO INTERNATIONAL, `coverage_type` = Marine Cargo on every row); mapped to `cargo`. Hull and machinery and marine liability have no data **[Q: class_of_business_rows]** |

## Transform tables (schema `dev_ethan_lee_marine_cargo_transform`)

### t_fx_rate
* Sources: `raw.fx_rates`.
* Grain / key: one row per `currency_code`.
* Rule: rate type ECLIPSE **[Q: fx_rate_type]**; latest `effective_date` on or before the valuation date (`QUALIFY row_number() ... = 1`). Columns: `currency_code`, `rate_to_usd`, `rate_type`, `effective_date`.
* Expectations:

| name | condition | action | fails today |
|---|---|---|---|
| fx_rate_positive | `rate_to_usd > 0` | fail | 0 |
| fx_one_rate_per_currency | one row per `currency_code` (checked in the pipeline as a count expectation) | fail | 0 |

* Quarantine: none (`fail` stops the update).

### t_policy
* Sources: `raw.pas_policy` left join `published.claim_policy` on `claim_policy.pas_policy_id = pas_policy.policy_id` (one_to_one, 0 orphans), join `t_fx_rate` on `currency_code`.
* Grain / key: one row per PAS policy, `policy_id` (219 rows today). Also `policy_number`, `claim_policy_id`.
* Columns: `underwriting_year`, `inception`, `expiration`, `class_of_business` (`CARGO INTERNATIONAL` -> `cargo`), `currency_code`, `gross_premium` (native), `written_premium_usd`, `earned_fraction` = least(1, greatest(0, (datediff(least(valuation_date, expiration), inception) + 1) / (datediff(expiration, inception) + 1))), `earned_premium_usd`, `valuation_date`.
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
| claim_loss_date_in_period | `accident_date BETWEEN inception AND expiration` | warn (kept, flagged) **[Q: loss_date_outside_period]** | 0 |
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

* Quarantine: `t_claim_financial_quarantine`.

## Published tables (schema `dev_ethan_lee_marine_cargo_published`)

### policy_loss_ratio
* Grain / key: one row per policy, `policy_id` (219 rows today, including 10 with no claims).
* Fed by: `t_policy` left join (`t_claim_financial` summed by `policy_id`) and (`t_claim` counted by `policy_id`).
* Dimensions: `policy_number`, `underwriting_year`, `class_of_business`, `inception`, `expiration`, `is_immature`, `valuation_date`.
* Measures (USD): `written_premium_usd`, `earned_premium_usd`, `paid_usd`, `outstanding_usd`, `recoveries_usd`, `ace_incurred_usd` (memo; already inside paid and outstanding), `incurred_usd`, `claim_count` (distinct claims, including the 1 claim with zero incurred **[Q: claim_count_basis]**), `loss_ratio` (null when earned premium <= 0).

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

## Expected results today (prototype, USD, valuation date 2026-12-25)

| underwriting_year | policies | earned premium | paid | outstanding | recoveries | incurred | claims | loss ratio |
|---|---|---|---|---|---|---|---|---|
| 2021 | 42 | 45,500,000 | 21,085,658 | 0 | 0 | 21,085,658 | 43 | 0.4634 |
| 2022 | 43 | 22,000,000 | 770,771 | 0 | 0 | 770,771 | 43 | 0.0350 |
| 2023 | 44 | 22,500,000 | 1,057,959 | 0 | 0 | 1,057,959 | 45 | 0.0470 |
| 2024 | 44 | 22,500,000 | 1,393,095 | 75,400 | 0 | 1,468,495 | 46 | 0.0653 |
| 2025 | 44 | 22,500,000 | 851,086 | 0 | 0 | 851,086 | 46 | 0.0378 |
| 2026 | 2 | 983,562 | 0 | 0 | 0 | 0 | 0 | 0.0000 |
| Portfolio | 219 | 135,983,562 | 25,158,570 | 75,400 | 0 | 25,233,970 | 223 | 0.1856 |

All rows are class `cargo`. With valuation date 2026-12-20 only 2026 changes (earned 969,863; portfolio earned 135,969,863, ratio 0.1856).
