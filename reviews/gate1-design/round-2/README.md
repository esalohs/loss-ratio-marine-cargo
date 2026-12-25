# Gate 1 (design), round 2: loss_ratio_marine_cargo

Session 23, wave d3, build run 387068054440848, 2026-12-25. Answer `questions.yaml` in this folder, set `sign_off`, commit, push, then run `wtw-agentic-de continue`. Full design: [docs/design/pipeline_design.md](../../../docs/design/pipeline_design.md). Round 1 ([round-1/README.md](../round-1/README.md)) was approved by ethan.lee@databricks.com on 2026-12-25; its 18 answers are recorded in [reviews/decisions.yaml](../../decisions.yaml). Round 2 asks only the table scope (listed every round) and one new choice that the valuation-date answer created.

## Summary

* Request: gross incurred loss ratio for the marine portfolio by underwriting year and class of business, with year and portfolio totals, showing earned premium, paid, outstanding, recoveries, incurred, claim count and loss ratio, plus the excluded records and why.
* Design: one pipeline. Transform tables `t_fx_rate`, `t_policy`, `t_claim`, `t_claim_financial` (with quarantine tables); published tables `policy_loss_ratio`, `loss_ratio_by_year_class`, `claim_financials`, `excluded_records`.
* Changed in round 2: premium is earned to the claims valuation date (2026-12-20) instead of the run date, as round 1 asked (`valuation_date`). Portfolio today (USD, all cargo): earned premium 135,969,863, incurred 25,233,970, loss ratio 0.1856.
* The authoritative control `client_incurred_claims` is still reproduced exactly on all 220 keys (rerun today, section [Control reproduction](#control-reproduction)).
* Things the data cannot do (accepted in round 1): only cargo exists, no voyage dates or open-cover declarations, every recovery is 0.

## How the round 1 answers are reflected

| question | answer | design change |
|---|---|---|
| source_table_scope | 6 recommended tables included, 9 excluded | none (as proposed) |
| exclusion_rules | 7 rules excluded; broker-office clients flagged only | none (as proposed) |
| class_of_business_rows | cargo_only | table comments of `policy_loss_ratio` and `loss_ratio_by_year_class` state that the source has no hull and machinery or marine liability business (owner note) |
| earned_premium_basis | pro_rata_daily_earned | none |
| valuation_date | claims_valuation_date | **changed**: `t_policy.valuation_date` = latest `valued_as_of` of the current claims financial rows (2026-12-20); expected results recomputed ([Valuation date](#valuation-date)) |
| voyage_and_declaration_data | proceed_without | none; all policies earned pro rata over the policy period |
| fx_rate_type | eclipse | none |
| ace_treatment | already_in_totals | none |
| recoveries_display | show_zero | none |
| underwriting_year_basis | policy_inception_year | none |
| immature_years | latest_two_years | none (2025 and 2026 at the 2026-12-20 valuation date) |
| loss_date_outside_period | keep_and_flag | none |
| claim_count_basis | all_claims | none |
| global_party_id_fan_out | accept | none; clients keyed on `party_id` |
| precedent_seed_cargo_demo_currency_conversion | change | one fixed ECLIPSE rate per currency (as proposed) |
| precedent_seed_cargo_demo_ibnr_excluded | carry_over | IBNR excluded |
| precedents_carry_over | earned_premium_denominator | none |
| precedents_not_applicable | net_of_reinsurance | none |

The only change request (`valuation_date`) is resolved in the ledger (`resolution.outcome: done`, round 2); `wtw-agentic-de open-requests --gate design` reports 0 open requests.

## Source table scope

Unchanged from round 1 (`docs/scope/proposed_scope.md`): 15 tables found, 6 included. The valuation date comes from `published.loss_claims_financial_detail`, which is already included, so the change needs no new source.

| table | round 1 answer | reason |
|---|---|---|
| raw.pas_policy | include | premium (`gross_premium`), inception, currency |
| published.claim_policy | include | links claims to PAS policies; keeps nil-claim policies |
| published.loss_claims | include | claim grain, client, status, loss date |
| published.loss_claims_financial_detail | include | paid, outstanding, recovered, incurred in native currency; valuation date (`valued_as_of`) |
| raw.client_party | include | client dimension (control `client_id`) |
| raw.fx_rates | include | currency conversion |
| the other 9 | exclude | see `docs/scope/proposed_scope.md` |

## Valuation date

Round 1 answer: `claims_valuation_date` (owner note: the domain context left the date as a placeholder; earning to the claims valuation date keeps premium, claims and the control on one date and makes the ratio repeatable). Design now: `valuation_date = max(valued_as_of)` over the current rows of `loss_claims_financial_detail`. Today all 447 current rows carry `valued_as_of` = 2026-12-20, the same date as the control.

| underwriting year | earned premium at run date 2026-12-25 (round 1) | earned premium at 2026-12-20 (round 2) | loss ratio |
|---|---|---|---|
| 2021-2025 | fully earned, unchanged | fully earned, unchanged | unchanged |
| 2026 | 983,562 | 969,863 | 0.0000 (no claims) |
| Portfolio | 135,983,562 | 135,969,863 | 0.1856 |

New expectations: `valuation_date_present` (fail, `t_policy`) and `financial_valued_at_valuation_date` (warn, `t_claim_financial`: a current row valued before the latest date); both fail 0 rows today.

New choice (question `valuation_date_rule`): read the date from the claims rows at every run (recommended; premium follows each claims revaluation and a rerun on the same claims data gives the same ratio), or fix it at 2026-12-20 (or a date given in the note) as a pipeline parameter, which keeps the ratio fixed even after claims are revalued.

## Joins

Unchanged from round 1. All six joins are within one source system (session 04, `docs/data_profiles/joins.json`), all proven with 0 orphans. There are no cross-system joins (`docs/joins/joins.json` lists none: one source system declared), so the sheet has no `cross_system_joins` list. No join failed, so there are no join findings. Generated with the decision ledger: 6 tables, 6 joins, no join question in round 1. Interactive diagram with measures and SQL: [erd.html](erd.html).

## Entity-relationship diagram

Generated from joins.json. Interactive version with measures and SQL: [erd.html](erd.html).
```mermaid
erDiagram
  PAS_POLICY {
    key policy_id PK
  }
  CLAIM_POLICY {
    key claim_policy_id PK
  }
  LOSS_CLAIMS {
    key claim_id PK
  }
  LOSS_CLAIMS_FINANCIAL_DETAIL {
    key loss_claims_financial_detail_id PK
  }
  CLIENT_PARTY {
    key party_id PK
  }
  FX_RATES {
    key currency_code PK
    key rate_type PK
    key effective_date PK
  }
  LOSS_CLAIMS }o--|| CLAIM_POLICY : "claim_policy_id = claim_policy_id"
  CLAIM_POLICY ||--|| PAS_POLICY : "pas_policy_id = policy_id"
  LOSS_CLAIMS_FINANCIAL_DETAIL }o--|| LOSS_CLAIMS : "claim_id = claim_id"
  LOSS_CLAIMS }o--|| CLIENT_PARTY : "client_party_id = party_id"
  LOSS_CLAIMS_FINANCIAL_DETAIL }o--|| FX_RATES : "currency_code = currency_code"
  PAS_POLICY }o--|| FX_RATES : "currency_code = currency_code"
```

## Data quality budget

Rows failing each `warn` and `drop` expectation (round 1 test queries, 2026-12-25, run 909590391155733; the two new expectations measured today in run 387068054440848). `fail` expectations (`fx_rate_positive`, `fx_one_rate_per_currency`, `policy_id_present`, `valuation_date_present`) also fail 0 rows.

| table | expectation | action | rows failing |
|---|---|---|---|
| t_policy | policy_period_valid | drop | 0 |
| t_policy | policy_currency_present | drop | 0 |
| t_policy | policy_fx_rate_found | drop | 0 |
| t_policy | policy_claim_link_present | warn | 0 |
| t_policy | earned_premium_positive | warn | 0 |
| t_claim | claim_policy_matched | drop | 0 |
| t_claim | claim_consistent | drop | 0 |
| t_claim | claim_loss_date_in_period | warn | 0 |
| t_claim | claim_client_not_broker_office | warn | 0 |
| t_claim | claim_client_found | warn | 0 |
| t_claim_financial | financial_claim_matched | drop | 0 |
| t_claim_financial | financial_is_current | drop | 0 |
| t_claim_financial | financial_consistent | drop | 0 |
| t_claim_financial | financial_currency_present | drop | 0 |
| t_claim_financial | financial_fx_rate_found | drop | 0 |
| t_claim_financial | financial_incurred_identity | warn | 0 |
| t_claim_financial | financial_amounts_non_negative | warn | 0 |
| t_claim_financial | financial_valued_at_valuation_date | warn | 0 |

Totals: failed = warn + drop rows = **0**; dropped = drop rows = **0**.

The owner can make these a hard limit on the pipeline wave by setting `build.pipeline_budget: {max_failed_records: 0, max_dropped_records: 0}` in `project.yaml` and rerunning `wtw-agentic-de init` before `continue`. Without it the counts are reported, not enforced.

## Control reproduction

Control `client_incurred_claims` (authoritative; 220 rows; native currency; as of 2026-12-20; tolerance relative 0.001, absolute 1.0), rerun today. The control is in native currency and does not use premium, so the valuation-date change does not affect it.

| measure | control | design | keys within tolerance |
|---|---|---|---|
| incurred | 24,668,994 | 24,668,994 | 220 / 220 |
| paid | 24,598,994 | 24,598,994 | 220 / 220 |
| outstanding | 70,000 | 70,000 | 220 / 220 |

220 control keys, 220 matched, 220 source keys. **Within tolerance.**

## Precedents

All four precedents from "Decisions: seed_cargo_demo" were answered in round 1 and are recorded in the ledger with their `precedent` reference: `earned_premium_denominator` carried over, `net_of_reinsurance` does not apply, `currency_conversion` changed (one fixed ECLIPSE rate per currency), `ibnr_excluded` carried over. None is asked again.

## Glossary

No project glossary term overrides the default glossary and there is no `glossary_conflicts.md`, so there is no glossary question.

## Queries

All read-only, serverless, 2026-12-25. `P` = `crb_we_di_dev.published`, `R` = `crb_we_di_dev.raw`. The expectation and control queries are in [round 1](../round-1/README.md#queries). Round 2 changes the loss ratio prototype only in the valuation date:

```sql
SELECT valued_as_of, is_current, count(*) FROM P.loss_claims_financial_detail GROUP BY 1, 2;  -- 2026-12-20, true, 447

WITH v AS (SELECT max(valued_as_of) vd FROM P.loss_claims_financial_detail WHERE is_current),
fx AS (SELECT currency_code, rate_to_usd FROM R.fx_rates, v WHERE rate_type = 'ECLIPSE' AND effective_date <= v.vd
       QUALIFY row_number() OVER (PARTITION BY currency_code ORDER BY effective_date DESC) = 1)
-- then as round 1, with earned_fraction = least(1, greatest(0, (datediff(least(v.vd, p.expiration), p.inception) + 1)
--                                          / (datediff(p.expiration, p.inception) + 1)))
```

Results by underwriting year are in `docs/design/pipeline_design.md` (Expected results today).
