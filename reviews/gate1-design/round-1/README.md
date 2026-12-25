# Gate 1 (design), round 1: loss_ratio_marine_cargo

Session 23, wave d3, build run 909590391155733, 2026-12-25. Answer `questions.yaml` in this folder, set `sign_off`, commit, push, then run `wtw-agentic-de continue`. Full design: [docs/design/pipeline_design.md](../../../docs/design/pipeline_design.md). This is round 1: there are no earlier answers and `reviews/decisions.yaml` does not exist yet.

## Summary

* Request: gross incurred loss ratio for the marine portfolio by underwriting year and class of business, with year and portfolio totals, showing earned premium, paid, outstanding, recoveries, incurred, claim count and loss ratio, plus the excluded records and why.
* Design: one pipeline. Transform tables `t_fx_rate`, `t_policy`, `t_claim`, `t_claim_financial` (with quarantine tables); published tables `policy_loss_ratio`, `loss_ratio_by_year_class`, `claim_financials`, `excluded_records`.
* The authoritative control `client_incurred_claims` is reproduced exactly on all 220 keys (section [Control reproduction](#control-reproduction)).
* Portfolio today (USD, all cargo): earned premium 135,983,562, incurred 25,233,970, loss ratio 0.1856; 2021 is 0.4634 because one claim of 20,010,000 sits on the single 25,000,000 policy.
* Things the data cannot do: only cargo exists (no hull and machinery or marine liability), no voyage dates or open-cover declarations (all policies are annual), and every recovery is 0.

## Source table scope

From session 20 (`docs/scope/proposed_scope.md`): 15 tables found, 6 proposed for inclusion. The excluded ones are report outputs, pipeline evidence, or raw and intermediate copies of data the curated tables already hold. `raw.eclipse_loss` is the only movement-grain source of `ClassOfBusiness` and the four recovery columns; they hold one class (Marine Cargo) and zero recoveries, so it adds nothing today.

| table | recommended | reason |
|---|---|---|
| raw.pas_policy | include | premium (`gross_premium`), inception, currency |
| published.claim_policy | include | links claims to PAS policies; keeps nil-claim policies |
| published.loss_claims | include | claim grain, client, status, loss date |
| published.loss_claims_financial_detail | include | paid, outstanding, recovered, incurred in native currency |
| raw.client_party | include | client dimension (control `client_id`) |
| raw.fx_rates | include | currency conversion |
| the other 9 | exclude | see `docs/scope/proposed_scope.md` |

## Joins

All six joins are within one source system (session 04, `docs/data_profiles/joins.json`), all proven with 0 orphans. **There are no cross-system joins**: `docs/plans/de_sources.json` declares one source system, so `docs/joins/joins.json` (session 22) lists none, and the sheet has no `cross_system_joins` list (a confirm list needs at least one item). If PAS and Eclipse should be separate systems, split `sources.systems` in `project.yaml` and rerun `init`; the PAS-to-claims link would then be proven as a cross-system join. No join failed, so there are no join findings. The interactive diagram with measures and SQL for each edge: [erd.html](erd.html).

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

Rows failing each `warn` and `drop` expectation today (test queries in [Queries](#queries)). `fail` expectations (`fx_rate_positive`, `fx_one_rate_per_currency`, `policy_id_present`) also fail 0 rows.

| table | expectation | action | rows failing today |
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

Totals: failed = warn + drop rows = **0**; dropped = drop rows = **0**.

The owner can make these a hard limit on the pipeline wave by setting `build.pipeline_budget: {max_failed_records: 0, max_dropped_records: 0}` in `project.yaml` and rerunning `wtw-agentic-de init` before `continue`. Without it the counts are reported, not enforced.

## Control reproduction

Control `client_incurred_claims` (authoritative; 43 PDF statements, 220 rows; extraction pass; native currency; as of 2026-12-20; tolerance relative 0.001, absolute 1.0). Rule: native-currency financials after the `drop` expectations, grouped by client (`client_party_id`), underwriting year (policy inception year) and currency.

| measure | control | design | keys within tolerance |
|---|---|---|---|
| incurred | 24,668,994 | 24,668,994 | 220 / 220 |
| paid | 24,598,994 | 24,598,994 | 220 / 220 |
| outstanding | 70,000 | 70,000 | 220 / 220 |

220 control keys, 220 matched, and the source has exactly 220 keys (no extra ones). By currency, incurred: EUR 1,225,526, GBP 1,683,995, USD 21,759,473, equal on both sides. **Within tolerance.** Cross-check: the existing report table `claims_stats_policy_summary` has the same USD paid, outstanding, incurred, claim count and written premium by year.

## Class of business

Every row is cargo: PAS `risk_covered` = CARGO INTERNATIONAL (219/219), claims `coverage_type` = Marine Cargo (223/223), Eclipse `ClassOfBusiness` = Marine Cargo (4553/4553). No table holds hull and machinery or marine liability. Default: publish cargo rows only and say in the table comment and the excluded-records note that the other two classes have no data. Alternative: add hull and machinery and marine liability rows with zero amounts and a null ratio.

## Earned premium

Only written premium exists (`gross_premium`, policy level, all USD). The domain context asks for annual policies to be earned pro rata by day to the valuation date. All 219 policies run 1 January to 31 December, so years 2021-2025 are fully earned and only the 2 policies of 2026 are partly earned (983,562 of 1,000,000 at 2026-12-25). Alternative: use written premium (136,000,000) and label it as written.

## Valuation date

The domain context says earn "up to the valuation date of today"; the claims and the control are valued 2026-12-20. Default: the pipeline run date (`current_date()`), as the domain context says. Alternative: the fixed claims valuation date 2026-12-20. The difference today is 13,699 of earned premium on underwriting year 2026 (983,562 vs 969,863); no ratio changes at four decimals.

## Voyage and declaration data

The domain context earns single-voyage cargo policies over the voyage dates and open covers from their declarations. The sources have no voyage start or end dates, no policy-type field and no declarations: every policy is an annual term with a premium of 500,000, 1,000,000 or 25,000,000 at 100% share. Until the data is provided, the design earns every policy pro rata over its policy period.

## FX rate

`fx_rates` has four rate types; each holds one constant rate per currency from 2020-01-01 to 2026-11-30. ECLIPSE: EUR 1.09, GBP 1.27; CLOSE: 1.09109, 1.27127; AVG: 1.08782, 1.26746; CRRNT: 1.09218, 1.27254. Premium is all USD, so the rate type changes only the claim amounts in EUR and GBP. Default: ECLIPSE (the rate the existing report uses; its column comment calls it the report default), latest rate on or before the valuation date, one rate per currency.

## Allocated claims expenses

The domain context defines incurred as paid + outstanding + allocated claims expenses - salvage and subrogation. In the source, `paid_total` and `outstanding_total` already include the expense parts (`incurred_total = paid_total + outstanding_total` on 447/447 rows, and each total = claim + medical + expense parts). Expense in incurred today: 121,285 in native currency over 446 rows. Default: do not add expenses again (the control reproduces exactly this way). Alternative: add `incurred_expense` on top, which double-counts it.

## Recoveries

Salvage and subrogation (`recovered_total`) is 0 on all 447 financial rows and on all Eclipse movements. Default: show recoveries as 0 and subtract them in incurred (no effect today). Alternative: show the column as null (not available).

## Underwriting year

Default, from the domain context: the year the policy incepted, for both claims and premium (policy inception year). It reproduces every control key. Alternative: the year of the loss date, which mixes claim and premium bases.

## Immature years

The domain context asks for recent underwriting years to be marked immature. Default: the latest two years (2025 and 2026 at a 2026 valuation date), since cargo claims mostly report within 24 months. Alternatives: the latest three years, or the current year only.

## Loss dates outside the policy period

The domain context asks to flag claims whose loss date is outside the policy period. Today 0 of 223 claims are outside. Default: keep them in the ratio, flag them and list them in `excluded_records` as flagged. Alternative: exclude them from the ratio.

## Claim count

223 claims; 1 has zero incurred (a nil claim). Default: count every claim, including nil claims (223). Alternative: count only claims with non-zero incurred (222).

## Exclusion rules

The records removed from the ratio (all go to `excluded_records` with the reason). Every rule removes 0 rows today.

| rule | removes today |
|---|---|
| claims with no matching policy | 0 |
| inconsistent claims (`is_inconsistent`) | 0 |
| inconsistent financial rows | 0 |
| non-current participations (`is_current` false) | 0 |
| financial rows with missing currency | 0 |
| rows with no FX rate | 0 |
| policies with an invalid period | 0 |

Not proposed as exclusions: broker-office clients (3 of 48 parties are broker offices; no claim uses one, and `loss_claims` documents that the client is always the insured, so they are flagged only), and the short-form duplicate claim references, which `loss_claims` already removes upstream (column comment on `broker_claim_number`).

## Client identifiers

The control's `client_id` is the party id (43/43 match), not the global party id (40/43). Global id 1001 belongs to two parties (1 and 101): a join on the global id would duplicate that client's rows (finding `global_party_id_fan_out`). The design keys clients on the party id only and never joins on the global id.

## Precedents

From `docs/research/06_precedents.md`: no lessons directory content; one published decisions Page, "Decisions: seed_cargo_demo" (line of business marine_cargo). This project has no line of business configured.

| precedent | verdict | conditions | evidence |
|---|---|---|---|
| earned_premium_denominator (general): earned premium | carry over | none | domain context asks for earned premium |
| net_of_reinsurance (line of business): net, gross separate | doesn't apply | "premium and claims recorded both gross and net": doesn't hold (line of business also unknown, but a failed condition decides) | no net or reinsurance amount in any included table (session 04 profiles); request asks for gross |
| ibnr_excluded (line of business): IBNR excluded | owner check | "claims data has no IBNR amounts": holds; line of business unknown | no IBNR column (session 04 profiles); domain context excludes IBNR |
| currency_conversion (general): month-end rates | adapt | "more than one currency": holds (USD, GBP, EUR); "month-end rates available": holds (daily rates) | domain context asks for one fixed rate per currency instead |

Applicable lessons: none (the lessons directory is empty). The two adapt / owner-check items are individual questions; the others are confirm lists.

## Glossary

The project overrides no default-glossary term (`docs/glossary/README.md`: 0 project terms), and there is no `glossary_conflicts.md`, so there is no glossary question. Shared terms are build context only and are never published.

## Queries

All read-only, serverless, 2026-12-25. `P` = `crb_we_di_dev.published`, `R` = `crb_we_di_dev.raw`, `C` = `crb_we_marine_uat.dev_ethan_lee_marine_cargo_transform._control_client_incurred_claims`.

Expectation counts (one statement per table; the other columns follow the same pattern):

```sql
SELECT count_if(p.expiration < p.inception) bad_period, count_if(p.gross_premium <= 0) nonpos_prem,
       count_if(p.currency_code IS NULL) null_ccy, count_if(cp.claim_policy_id IS NULL) no_claim_policy
FROM R.pas_policy p LEFT JOIN P.claim_policy cp ON cp.pas_policy_id = p.policy_id;

SELECT count_if(cp.claim_policy_id IS NULL) orphan_policy, count_if(lc.is_inconsistent) inconsistent,
       count_if(lc.accident_date < cp.policy_effective_date OR lc.accident_date > cp.policy_expiration_date) outside,
       count_if(c.is_broker_office) broker, count_if(c.party_id IS NULL) no_client
FROM P.loss_claims lc LEFT JOIN P.claim_policy cp ON cp.claim_policy_id = lc.claim_policy_id
LEFT JOIN R.client_party c ON c.party_id = lc.client_party_id;

SELECT count_if(lc.claim_id IS NULL) orphan_claim, count_if(NOT f.is_current) noncur, count_if(f.is_inconsistent) incons,
       count_if(f.currency_code IS NULL OR trim(f.currency_code) = '') null_ccy,
       count_if(abs(f.incurred_total - (f.paid_total + f.outstanding_total)) > 0.005) identity,
       count_if(f.paid_total < 0 OR f.outstanding_total < 0) negatives, count_if(fx.currency_code IS NULL) no_fx
FROM P.loss_claims_financial_detail f LEFT JOIN P.loss_claims lc ON lc.claim_id = f.claim_id
LEFT JOIN (SELECT DISTINCT currency_code FROM R.fx_rates WHERE rate_type = 'ECLIPSE') fx ON fx.currency_code = f.currency_code;
```

Control reproduction:

```sql
WITH src AS (
  SELECT CAST(lc.client_party_id AS STRING) client_id, CAST(year(p.inception) AS STRING) underwriting_year, f.currency_code,
         sum(f.incurred_total - f.recovered_total) inc, sum(f.paid_total) paid, sum(f.outstanding_total) os
  FROM P.loss_claims_financial_detail f JOIN P.loss_claims lc ON lc.claim_id = f.claim_id
  JOIN P.claim_policy cp ON cp.claim_policy_id = lc.claim_policy_id JOIN R.pas_policy p ON p.policy_id = cp.pas_policy_id
  WHERE f.is_current AND NOT f.is_inconsistent AND NOT lc.is_inconsistent GROUP BY 1, 2, 3)
SELECT count(*) ctl_keys, count(s.client_id) matched,
  count_if(abs(c.incurred - s.inc) <= greatest(1.0, 0.001 * abs(c.incurred))) inc_ok,
  count_if(abs(c.paid - s.paid) <= greatest(1.0, 0.001 * abs(c.paid))) paid_ok,
  count_if(abs(c.outstanding - s.os) <= greatest(1.0, 0.001 * abs(c.outstanding))) os_ok
FROM C c LEFT JOIN src s ON c.client_id = s.client_id AND c.underwriting_year = s.underwriting_year AND c.currency_code = s.currency_code;
```

Loss ratio prototype (policy level first, then rollup; `v` = valuation date):

```sql
WITH fx AS (SELECT currency_code, rate_to_usd FROM R.fx_rates WHERE rate_type = 'ECLIPSE'
            QUALIFY row_number() OVER (PARTITION BY currency_code ORDER BY effective_date DESC) = 1),
fin AS (SELECT lc.claim_policy_id, lc.claim_id, f.paid_total * fx.rate_to_usd paid, f.outstanding_total * fx.rate_to_usd os,
               (f.incurred_total - f.recovered_total) * fx.rate_to_usd inc
        FROM P.loss_claims_financial_detail f JOIN P.loss_claims lc ON lc.claim_id = f.claim_id JOIN fx USING (currency_code)
        WHERE f.is_current AND NOT f.is_inconsistent AND NOT lc.is_inconsistent),
pc AS (SELECT claim_policy_id, sum(paid) paid, sum(os) os, sum(inc) inc, count(DISTINCT claim_id) claims FROM fin GROUP BY 1),
pol AS (SELECT year(p.inception) uy,
          p.gross_premium * fx.rate_to_usd * least(1.0, greatest(0.0,
            (datediff(least(DATE'v', p.expiration), p.inception) + 1) / (datediff(p.expiration, p.inception) + 1))) ep,
          coalesce(pc.paid, 0) paid, coalesce(pc.os, 0) os, coalesce(pc.inc, 0) inc, coalesce(pc.claims, 0) claims
        FROM R.pas_policy p JOIN fx USING (currency_code)
        LEFT JOIN P.claim_policy cp ON cp.pas_policy_id = p.policy_id LEFT JOIN pc ON pc.claim_policy_id = cp.claim_policy_id)
SELECT uy, sum(ep), sum(paid), sum(os), sum(inc), sum(claims), CASE WHEN sum(ep) > 0 THEN sum(inc) / sum(ep) END lr
FROM pol GROUP BY ROLLUP(uy);
```

Results by underwriting year are in `docs/design/pipeline_design.md` (Expected results today).
