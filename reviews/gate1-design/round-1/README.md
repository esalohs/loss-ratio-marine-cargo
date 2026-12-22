# Gate 1 design review, round 1: loss_ratio_marine_cargo

Build run 38903460339659, session 23, 2026-12-22. Answer every question in [questions.yaml](questions.yaml), fill `sign_off`, commit and push, then run `wtw-agentic-de continue`. The full design is in [docs/design/pipeline_design.md](../../../docs/design/pipeline_design.md). All figures come from read-only test queries run on 2026-12-22.

## Source table scope

The scope has 15 tables: 8 to include and 7 to exclude (session 20, confirmed by the d2 profiles). The included tables are claim movements (`stg__eclipse_loss`), the claim x interest roll-up (`int__eclipse_claims_rebuilt`), claims (`loss_claims`), claim financials (`loss_claims_financial_detail`), the claim-to-policy bridge (`claim_policy`), policies and premium (`pas_policy`), FX rates (`fx_rates`) and clients (`client_party`). The excluded tables are a duplicate participation layer, raw movements, two report outputs and three test logs.

## Joins

The design uses only joins that d2 proved: claim to policy (many_to_one, 0 orphans), policy bridge to policy (one_to_one), claim to client on the local party id (many_to_one), claim x interest to claim, financial detail to claim, and an as-of FX lookup. Three joins failed in d2 and are not used: `loss_claims_to_client_party_global` (10.31% orphans), `stg_to_client_party_global` (many-to-many) and `stg_to_client_party` (10.53% orphans). They are listed as `join_failed_*` findings, each recommended accept.

**Cross-system joins:** `docs/joins/joins.json` lists 0 joins, so there are no cross-system joins to confirm. The `cross_system_joins` confirm list is omitted, because a confirm list needs at least one item.

### Entity-relationship diagram

Generated from joins.json. Interactive version with measures and SQL: [erd.html](erd.html).
```mermaid
erDiagram
  STG__ECLIPSE_LOSS {
    key LossId PK
  }
  INT__ECLIPSE_CLAIMS_REBUILT {
    key BrokerClaimNumber PK
    key CurrencyCode PK
    key interest PK
  }
  LOSS_CLAIMS {
    key claim_id PK
  }
  LOSS_CLAIMS_FINANCIAL_DETAIL {
    key loss_claims_financial_detail_id PK
  }
  CLAIM_POLICY {
    key claim_policy_id PK
  }
  PAS_POLICY {
    key policy_id PK
  }
  FX_RATES {
    key currency_code PK
    key rate_type PK
    key effective_date PK
  }
  CLIENT_PARTY {
    key party_id PK
  }
  STG__ECLIPSE_LOSS }o--|| LOSS_CLAIMS : "BrokerClaimNumber = broker_claim_number"
  INT__ECLIPSE_CLAIMS_REBUILT }o--|| LOSS_CLAIMS : "BrokerClaimNumber = broker_claim_number"
  STG__ECLIPSE_LOSS }o--|| INT__ECLIPSE_CLAIMS_REBUILT : "BrokerClaimNumber = BrokerClaimNumber, CurrencyCode = CurrencyCode, interest = interest"
  LOSS_CLAIMS_FINANCIAL_DETAIL }o--|| LOSS_CLAIMS : "claim_id = claim_id"
  LOSS_CLAIMS }o--|| CLAIM_POLICY : "claim_policy_id = claim_policy_id"
  CLAIM_POLICY ||--|| PAS_POLICY : "pas_policy_id = policy_id"
  CLAIM_POLICY ||--|| PAS_POLICY : "policy_number = policy_number"
  STG__ECLIPSE_LOSS }o--|| PAS_POLICY : "PASPolicyId = policy_id"
  STG__ECLIPSE_LOSS }o--|| PAS_POLICY : "PolicyNumber = policy_number"
  LOSS_CLAIMS }o--|| CLIENT_PARTY : "client_party_id = party_id"
  LOSS_CLAIMS }o..|| CLIENT_PARTY : "FAILED: client_party_id = global_party_id"
  STG__ECLIPSE_LOSS }o..o{ CLIENT_PARTY : "FAILED: GlobalClientId = global_party_id"
  STG__ECLIPSE_LOSS }o..|| CLIENT_PARTY : "FAILED: GlobalClientId = party_id"
  STG__ECLIPSE_LOSS }o--|| FX_RATES : "CurrencyCode = currency_code"
  LOSS_CLAIMS_FINANCIAL_DETAIL }o--|| FX_RATES : "currency_code = currency_code"
  %% lineage (derived): STG__ECLIPSE_LOSS -> INT__ECLIPSE_CLAIMS_REBUILT
```

## Claim amount source

Curated financial detail, summed by client, underwriting year and currency, reproduces the control on 220/220 keys. On the movement layer, no tested rule reproduces the curated incurred total of 24,668,994:

| rule on movements | incurred | paid | outstanding |
| --- | --- | --- | --- |
| plain sum | 185,420 | 65,914 | 119,506 |
| active rows only | 70,010 | 10 | 70,000 |
| latest movement per participation and interest | -4,692,994.8 | -4,779,274.8 | 86,280 |

## Control reconciliation

Control `client_incurred_claims` (authoritative; tolerance relative 0.001, absolute 1.0). A full outer join gives 220 keys: 0 only in the control, 0 only in the source, and 220 within tolerance. Totals, source vs control: incurred 24,668,994.00 vs 24,668,994; paid 24,598,994.00 vs 24,598,994; outstanding 70,000.00 vs 70,000.

## General average

The claim x interest roll-up, summed to claim x currency, matches curated paid on 224/224 pairs and outstanding on 224/224 pairs. General average has non-zero amounts on 1 claim (USD, 91,000 paid). Cargo paid is 24,388,709 and expenses paid is 119,285.

## Underwriting year

The default is the year of policy inception. Premium (USD) by year:

| year | policies | gross premium |
| --- | --- | --- |
| 2021 | 42 | 45,500,000 |
| 2022 | 43 | 22,000,000 |
| 2023 | 44 | 22,500,000 |
| 2024 | 44 | 22,500,000 |
| 2025 | 44 | 22,500,000 |
| 2026 | 2 | 1,000,000 |

Test incurred-to-gross-premium ratio (USD, ECLIPSE rate, all interests): 2021 0.4634, 2022 0.0350, 2023 0.0470, 2024 0.0653, 2025 0.0378. 2026 has no claims.

## Client grain

`client_party` has 5 rows whose local id differs from the global group id. The control client ids match the local party id. Party 101, which shares a group with party 1, has 0 claims today.

## Premium basis

The sources hold only written gross premium (`pas_policy.gross_premium`, all USD, 100% share). There is no earned premium, so precedent `seed_cargo_demo/earned_premium_denominator` is adapted: the recommendation is written premium unless earned premium is provided (data gap `earned_premium_source`).

## Premium client

Each of the 209 policies with claims has exactly 1 claim client, and the insured name matches that client on 209/209. The 10 policies without claims all match a client by insured name.

## Currency

Claims are in USD, GBP and EUR, and premium is USD only. Month-end rates exist (249 month-end dates for each rate type). The request asks for both original currency and USD, so precedent `seed_cargo_demo/currency_conversion` is adapted: keep original currency and add USD.

## FX rate type

Rate types are ECLIPSE, CLOSE, CRRNT and AVG, each with 2,526 daily dates up to 2026-11-30. ECLIPSE on 2026-11-30: USD 1.00, GBP 1.27, EUR 1.09.

## FX rate date

The valuation date is 2026-12-20. The latest rate for every currency and type is 2026-11-30, 20 days earlier.

## Original currency loss ratio

Premium is charged in USD only, so a per-currency ratio would need premium converted into each claim currency. The recommendation is a USD ratio, with loss amounts also shown in original currency.

## Net of recoveries

All recovery amounts are 0 today, so net equals gross. The net columns are kept so future recoveries flow through.

## Conveyance

No source column records conveyance. Until a source is provided, the dimension is `unknown` (data gap `conveyance_source`).

## Staging claim filter

Raw movements have 82 rows from 4 claims that are absent from staging and from the curated claim tables. The control reconciles without them.

## Data quality budget

Every warn and drop expectation in the design fails 0 rows today:

| table | expectation | action | rows failing today |
| --- | --- | --- | --- |
| t_claim | accident_in_policy_period | warn | 0 |
| t_claim | claim_has_policy | drop | 0 |
| t_claim | claim_has_client | drop | 0 |
| t_claim_financials | incurred_equals_paid_plus_outstanding | warn | 0 |
| t_claim_financials | amounts_not_negative | warn | 0 |
| t_claim_financials | known_currency | drop | 0 |
| t_claim_financials | claim_exists | drop | 0 |
| t_claim_financials | is_current | drop | 0 |
| t_claim_interest | amounts_not_negative | warn | 0 |
| t_claim_interest | ties_to_financials | warn | 0 |
| t_claim_interest | known_interest | drop | 0 |
| t_claim_interest | claim_exists | drop | 0 |
| t_policy | premium_currency_usd | warn | 0 |
| t_policy | policy_has_client | warn | 0 |
| t_policy | premium_positive | drop | 0 |
| t_policy | inception_present | drop | 0 |
| t_fx_rate | rate_fresh | warn | 0 |
| t_fx_rate | rate_positive | drop | 0 |

Totals: failed = 0 (warn + drop), dropped = 0. To enforce a budget, the owner can set `build.pipeline_budget: {max_failed_records, max_dropped_records}` in project.yaml, then rerun `wtw-agentic-de init` before `continue`. Otherwise these counts are reported but not enforced.

## Precedents

| precedent | conditions | verdict |
| --- | --- | --- |
| seed_cargo_demo/earned_premium_denominator (general) | no conditions; earned premium not in the sources | adapt (question) |
| seed_cargo_demo/currency_conversion (general) | more than one currency: holds; month-end rates: holds | adapt (question) |
| seed_cargo_demo/ibnr_excluded (line_of_business) | no IBNR amounts: holds | carry over |
| seed_cargo_demo/net_of_reinsurance (line_of_business) | gross and net of reinsurance recorded: does not hold | does not apply |
| seed_hull_demo/claim_count_basis (general) | claims carry an event identifier: does not hold (always empty) | does not apply |

Lessons that apply: "Confirm the premium basis before profiling" (seed_cargo_demo, general), which is why `premium-basis` comes first among the premium questions; and "Check currency mixing early" (seed_cargo_demo, marine_cargo), applied in `currency`. Not applied: the seed_hull_demo deductibles lesson (marine hull).

## Glossary

Shared glossary dry run (`wtw-agentic-de shared-glossary --dry-run`, report [shared_terms.md](shared_terms.md)). No row `differs`, the project has 0 override terms, and there is no glossary conflicts file, so this round has no glossary questions.


Shared domain: `domains/c1589a62-5933-4abc-a8f6-b9396d370725` (parent of pages_domain). Dry run: nothing changed.

| term | action | page id | status | reason |
| --- | --- | --- | --- | --- |
| Claim | would create | - | DRAFT | not in the shared domain |
| Claim section | would create | - | DRAFT | not in the shared domain |
| Claimant | would create | - | DRAFT | not in the shared domain |
| Client | would create | - | DRAFT | not in the shared domain |
| Coverage | would create | - | DRAFT | not in the shared domain |
| Damage | would create | - | DRAFT | not in the shared domain |
| Incident | would create | - | DRAFT | not in the shared domain |
| Insurer | would create | - | DRAFT | not in the shared domain |
| Layer | would create | - | DRAFT | not in the shared domain |
| Loss | would create | - | DRAFT | not in the shared domain |
| Movement | would create | - | DRAFT | not in the shared domain |
| Participation | would create | - | DRAFT | not in the shared domain |
| Placement | would create | - | DRAFT | not in the shared domain |
| Policy | would create | - | DRAFT | not in the shared domain |
| Reserve | would create | - | DRAFT | not in the shared domain |
| Settlement | would create | - | DRAFT | not in the shared domain |
