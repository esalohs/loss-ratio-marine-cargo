# Pipeline design: loss_ratio_marine_cargo (Gate 1, round 1)

Session 23 (wave d3), run 38903460339659, 2026-12-22. Read-only SQL on serverless. Nothing is built until Gate 1 is signed off ([reviews/gate1-design/round-1/README.md](../../reviews/gate1-design/round-1/README.md)).

**Request:** marine cargo loss ratio by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD, with general average (GA) claims tracked separately.

**Destination:** catalog `crb_we_marine_uat`; transform schema `dev_ethan_lee_transform_v2`; published schema `dev_ethan_lee_published_v2`. One Lakeflow Spark Declarative Pipeline (`de_pipeline`) writes both layers.

**Inputs:** the 8 tables marked include in `docs/scope/proposed_scope.md`, with joins from `docs/data_profiles/joins.json`. There are no cross-system joins: `docs/joins/joins.json` (session 22) lists 8 tables and 0 joins.

## Key design choices (defaults, confirmed or changed at Gate 1)

| # | Choice | Default in this design | Gate 1 question |
|---|---|---|---|
| 1 | Source of claim amounts | `published.loss_claims_financial_detail`: it reproduces the control exactly (220/220 keys) | `claim_amount_source` |
| 2 | GA split | `transform.int__eclipse_claims_rebuilt` `interest`: its paid and outstanding totals match financial detail on 224/224 claim-currency pairs | `general_average_split` |
| 3 | Movement-level staging (`stg__eclipse_loss`) | Lineage and attributes only, no amounts: none of the tested movement rules reproduces financial detail | `claim_amount_source` |
| 4 | Underwriting year | Year of policy inception (`pas_policy.inception`) | `underwriting_year_definition` |
| 5 | Client | Local party `client_party.party_id` from `loss_claims.client_party_id` | `client_grain` |
| 6 | Premium | `pas_policy.gross_premium` (written, USD, 100% share) | `precedent_seed_cargo_demo_earned_premium_denominator` |
| 7 | Premium by client | Through the policy's claims, or `insured_name = client_party.party_name` for policies without claims | `premium_client_attribution` |
| 8 | USD conversion | ECLIPSE rate, latest `effective_date` on or before the valuation date (2026-12-20) | `fx_rate_type`, `fx_rate_date` |
| 9 | Original-currency loss ratio | Claims converted to the premium currency (USD); loss amounts are also shown in original currency | `original_currency_loss_ratio` |
| 10 | Net of recoveries | net = gross - recoveries; recoveries are 0 today | `net_of_recoveries` |
| 11 | Conveyance | Not available in any source; the dimension is `unknown` until a source is provided | data gap `conveyance_source` |
| 12 | Staging claim filter (82 raw rows of 4 claims) | Follow the curated layers (the 4 claims are also absent from the claim tables) | `staging_claim_filter` |

## Transform tables (`crb_we_marine_uat.dev_ethan_lee_transform_v2`)

Every transform table has a `<table>_quarantine` table in the same schema. It holds the rows that fail a `drop` expectation, plus `_failed_expectations` and `_ingested_at`. Failure counts are from test queries run on 2026-12-22 against the current sources.

### t_claim

* Sources: `published.loss_claims` (223), `published.claim_policy` (219), `raw.pas_policy` (219), `raw.client_party` (48).
* Grain: one row per claim. Key: `claim_id`.
* Columns: `claim_id`, `broker_claim_number`, `claim_status_code`, `accident_date`, `close_date`, `client_party_id`, `claim_policy_id`, `policy_id` (`pas_policy_id`), `policy_number`, `policy_inception`, `policy_expiration`, `underwriting_year` (= `year(policy_inception)`), `conveyance` (`'unknown'` until a source exists), `claim_scope_code`.
* Cleaning: trim the code columns. Dedup: none needed (`claim_id` is unique, 0 duplicates).
* Matching: `loss_claims.claim_policy_id = claim_policy.claim_policy_id` (many_to_one, 0 orphans), `claim_policy.pas_policy_id = pas_policy.policy_id` (one_to_one, 0 orphans), `loss_claims.client_party_id = client_party.party_id` (many_to_one, 0 orphans). Not used: the joins on `global_party_id` and `GlobalClientId` (failed in d2).

| expectation | condition | action | fails today |
|---|---|---|---|
| claim_has_policy | `policy_id IS NOT NULL` | drop | 0 |
| claim_has_client | client found in `client_party` | drop | 0 |
| accident_in_policy_period | `accident_date BETWEEN policy_inception AND policy_expiration` | warn | 0 |
| claim_key_unique | `claim_id` unique | fail | 0 |

### t_claim_financials

* Source: `published.loss_claims_financial_detail` (447).
* Grain: one row per claim participation (`loss_claims_financial_detail_id`), current as of `valued_as_of` (2026-12-20). Key: `loss_claims_financial_detail_id`.
* Columns: `claim_id`, `currency_code`, `incurred_total`, `paid_total`, `outstanding_total`, `recovered_total`, the claim, medical and expense components, `valued_as_of`.
* Cleaning: keep `is_current = true` (all 447 rows today). Dedup: none needed (key unique).
* Matching: `claim_id` to `t_claim` (many_to_one, 0 orphans).

| expectation | condition | action | fails today |
|---|---|---|---|
| incurred_equals_paid_plus_outstanding | `abs(incurred_total - paid_total - outstanding_total) <= 0.005` | warn | 0 |
| amounts_not_negative | incurred, paid, outstanding >= 0 | warn | 0 |
| known_currency | `currency_code IN ('USD','GBP','EUR')` | drop | 0 |
| claim_exists | `claim_id` in `t_claim` | drop | 0 |
| is_current | `is_current` | drop | 0 |

### t_claim_interest

* Source: `transform.int__eclipse_claims_rebuilt` (670), matched to `t_claim` on `BrokerClaimNumber = broker_claim_number` (many_to_one, 0 orphans).
* Grain: one row per claim, currency and interest (`cargo`, `expenses`, `general average`). Key: (`claim_id`, `currency_code`, `interest`).
* Columns: `claim_id`, `currency_code`, `interest`, `is_general_average` (`interest = 'general average'`), `paid` (= `paid_indemnity + paid_fees`), `outstanding`, `incurred` (= `paid + outstanding`).
* Rule check: summed to claim x currency, `paid` matches financial detail `paid_total` on 224/224 pairs (24,598,994 both sides). Summed `outstanding` matches `outstanding_total` on 224/224 pairs (70,000 both sides). The maximum per pair matches only 222/224, so the rule is the sum.
* Today: GA has non-zero amounts on 1 claim (USD, paid 91,000, outstanding 0). Cargo paid is 24,388,709 and expenses paid 119,285.

| expectation | condition | action | fails today |
|---|---|---|---|
| known_interest | `interest IN ('cargo','expenses','general average')` | drop | 0 |
| claim_exists | broker claim found in `t_claim` | drop | 0 |
| amounts_not_negative | `paid >= 0 AND outstanding >= 0` | warn | 0 |
| ties_to_financials | per claim x currency, `sum(paid)` and `sum(outstanding)` equal `t_claim_financials` within 1.0 | warn | 0 pairs |

### t_policy

* Sources: `raw.pas_policy` (219), `raw.client_party` (48), `t_claim`.
* Grain: one row per policy. Key: `policy_id`.
* Columns: `policy_id`, `policy_number`, `inception`, `expiration`, `underwriting_year` (= `year(inception)`), `gross_premium`, `currency_code`, `hereto_share_pct`, `client_party_id`.
* Client attribution: the single client of the policy's claims (every one of the 209 policies with claims has exactly 1 client). For the 10 policies without claims, the party whose `party_name` equals `insured_name`. All 10 match, and the same name rule agrees with the claim client on 209/209 policies.

| expectation | condition | action | fails today |
|---|---|---|---|
| premium_positive | `gross_premium > 0` | drop | 0 |
| inception_present | `inception IS NOT NULL AND expiration >= inception` | drop | 0 |
| premium_currency_usd | `currency_code = 'USD'` | warn | 0 |
| policy_has_client | `client_party_id IS NOT NULL` | warn | 0 |

### t_fx_rate

* Source: `raw.fx_rates` (30,312).
* Grain: one row per currency, rate type and effective date. Key: (`currency_code`, `rate_type`, `effective_date`).
* Rule: as-of lookup, using the latest `effective_date` on or before the conversion date, for the chosen `rate_type` (default ECLIPSE).
* Today the latest rate for every currency and rate type is 2026-11-30, 20 days before the valuation date. ECLIPSE on 2026-11-30: USD 1.00, GBP 1.27, EUR 1.09.

| expectation | condition | action | fails today |
|---|---|---|---|
| rate_positive | `rate_to_usd > 0` | drop | 0 |
| rate_fresh | latest rate within 31 days of the valuation date | warn | 0 (20 days) |

### t_client

* Source: `raw.client_party` (48). Grain: one row per party. Key: `party_id`.
* Columns: `party_id`, `party_name`, `global_party_id`, `is_broker_office`.

| expectation | condition | action | fails today |
|---|---|---|---|
| party_key_unique | `party_id` unique | fail | 0 |

### Not used for amounts: stg__eclipse_loss

`transform.stg__eclipse_loss` (4,471 movement rows) is kept as lineage only. None of the tested rules reproduces financial detail incurred (24,668,994):

| rule | incurred | paid | outstanding |
|---|---|---|---|
| plain sum of all movements | 185,420 | 65,914 | 119,506 |
| `IsActive` rows only | 70,010 | 10 | 70,000 |
| latest `mv_id` per participation and interest | -4,692,994.8 | -4,779,274.8 | 86,280 |

The pre-built `int__eclipse_claims_rebuilt` rule (per its column comments: signed net per participation, fee deduplication, latest outstanding balance) does reconcile, so the design reads that table instead of re-deriving it.

## Published tables (`crb_we_marine_uat.dev_ethan_lee_published_v2`)

### claim_loss

* Fed by: `t_claim`, `t_claim_interest`, `t_fx_rate`.
* Grain: one row per claim, currency and interest. Key: (`claim_id`, `currency_code`, `interest`).
* Dimensions: `underwriting_year`, `client_party_id`, `conveyance`, `interest`, `is_general_average`, `claim_status_code`, `currency_code`, `policy_id`.
* Measures (original currency): `paid`, `outstanding`, `incurred_gross`, `recoveries` (0 today), `incurred_net` (= gross - recoveries). The same measures in USD (`*_usd`) use the as-of rate at the valuation date and carry `fx_rate_type` and `fx_rate_date`.

### policy_loss_ratio

* Fed by: `t_policy`, `claim_loss` (claims are summed to the policy first, so premium is never repeated per claim row).
* Grain: one row per policy. Key: `policy_id`.
* Dimensions: `underwriting_year`, `client_party_id`, `conveyance`.
* Measures: `gross_premium_usd`; `incurred_gross_usd`, `incurred_net_usd`, `paid_usd`; the same with GA excluded (`*_ex_ga_usd`) and GA only (`*_ga_usd`); `claim_count` (distinct claims). Ratios are computed in the metric views as sum(incurred) / sum(premium), not stored per row.
* Test (ECLIPSE at 2026-12-20, all interests, gross): incurred USD / gross premium by underwriting year: 2021 0.4634, 2022 0.0350, 2023 0.0470, 2024 0.0653, 2025 0.0378, 2026 no claims (premium 1,000,000).

### claim_loss_by_client_year_currency

* Fed by: `t_claim`, `t_claim_financials`.
* Grain: one row per client, underwriting year and currency (the control's grain). Measures: `incurred`, `paid`, `outstanding` in original currency. This is the table that session 26 reconciles.

### dim_client, dim_policy

* `dim_client` from `t_client` (one row per `party_id`). `dim_policy` from `t_policy` (one row per `policy_id`, with `underwriting_year`).

## Authoritative controls

### client_incurred_claims (authoritative, tolerance relative 0.001, absolute 1.0, native currency)

* Rule: `t_claim_financials` joined to `t_claim` (client and policy). Group by `client_party_id` (as string), `year(pas_policy.inception)` and `currency_code`, then sum `incurred_total`, `paid_total` and `outstanding_total`. Published as `claim_loss_by_client_year_currency`.
* Test result: 220 keys after a full outer join with the control. 0 are only in the control, 0 only in the source, and 220/220 are within tolerance on all three measures.
* Totals: incurred 24,668,994.00 vs 24,668,994; paid 24,598,994.00 vs 24,598,994; outstanding 70,000.00 vs 70,000. **Within tolerance.**
* The local `party_id` reproduces the control's client 1. Party 101 (which shares global id 1001 with party 1) has 0 claims in `loss_claims`, so the control cannot distinguish local from global grain today.

## Data quality budget

Every `warn` and `drop` expectation above fails 0 rows today: failed = 0, dropped = 0.
