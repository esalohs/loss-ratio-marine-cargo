# 06 Precedents — marine_cargo_loss_ratio

## Summary
Earlier projects left 5 decisions that this project may reuse and 2 lessons that apply. The 5 decisions come from published `Decisions:` Pages of two earlier projects (seed_cargo_demo, marine_cargo; seed_hull_demo, marine_hull). They cover the premium basis, gross vs net of reinsurance, IBNR, currency conversion and the claim count basis. None is adopted here: Gate 1 (session 23) proposes them as defaults and the owner confirms or changes each one. For each decision, the conditions it depends on are marked holds, doesn't hold or unknown from the evidence available in wave d1, which is metadata only (no profiling yet).

## Method
* Pages: listed the project's Pages domain and its parent domain (CRB Marine). `shared_domain_id` and `precedents.page_domains` are not configured (both empty), so the parent domain was used as the extra discovery domain. This is an assumption; see the session summary.
* Kept only published Pages titled `Decisions: <project>`. Skipped 1 draft (`Decisions: seed_draft_demo`). This project has no Page of its own yet.
* Parsed each Page with `precedents.parse_decisions_page` and kept decisions where `precedents.eligible(decision, "marine_cargo", page_line_of_business)` is true. Project-scope decisions and line-of-business decisions from another line are never proposed.
* Lessons: read every `LESSONS.md` under the precedents lessons directory (2 projects; neither is this project).

## Eligible decisions
| project | decision_id | question | answer | rationale | conditions (depends_on) | scope |
|---|---|---|---|---|---|---|
| seed_cargo_demo | earned_premium_denominator | Is the loss ratio denominator earned or written premium? | Earned premium. | Loss ratio compares losses with the premium for the cover actually provided in the period. | none | general |
| seed_cargo_demo | net_of_reinsurance | Should premium and claims be shown gross or net of reinsurance? | Net of reinsurance, with gross kept as a separate measure. | Cargo results are managed net; gross is needed for broker reporting. | premium and claims are recorded both gross and net of reinsurance | line_of_business (marine_cargo) |
| seed_cargo_demo | ibnr_excluded | Do incurred claims include IBNR? | Paid plus case reserves only; IBNR excluded until an actuarial feed exists. | No reliable IBNR at policy level for cargo. | the claims data has no IBNR amounts | line_of_business (marine_cargo) |
| seed_cargo_demo | currency_conversion | Report amounts in original currency or one reporting currency? | Converted to the reporting currency at month-end rates. | Policies are written in several currencies. | transactions are recorded in more than one currency; month-end exchange rates are available | general |
| seed_hull_demo | claim_count_basis | Is a claim counted per event or per policy affected? | Per event. | Avoids double counting events that touch several policies. | claims carry an event identifier | general |

Terms named by these decisions: Loss ratio, Earned premium, Net written premium, Incurred claims, Gross written premium, Claim count.

## Condition check (wave d1, metadata only)
| decision_id | condition | result | evidence |
|---|---|---|---|
| earned_premium_denominator | none | n/a | No earned premium column in `raw.pas_policy` or `published.claims_stats_policy_summary` (only `gross_premium`, `gross_premium_usd`); the default answer may not be computable from these sources (`02_kpi_definitions.md`). |
| net_of_reinsurance | premium and claims are recorded both gross and net of reinsurance | doesn't hold (on metadata; confirm in profiling) | No reinsurance columns in any of the 15 source tables. The `Recovery*` and `recovered_*` columns are salvage, subrogation and indemnity recoveries, not reinsurance. The request's gross/net axis is gross vs net of recoveries, a different question. |
| ibnr_excluded | the claims data has no IBNR amounts | holds (on metadata; confirm in profiling) | No IBNR column in the 15 source tables; incurred columns are `TotalIncurred`, `incurred_*`, `incurred_usd`. |
| currency_conversion | transactions are recorded in more than one currency | unknown | `CurrencyCode` / `currency_code` columns exist and `raw.fx_rates` has `rate_to_usd`, but the number of distinct currencies is not yet profiled. The request asks for original currency and USD. |
| currency_conversion | month-end exchange rates are available | unknown | `raw.fx_rates` has `rate_type` and `effective_date`; whether month-end rates exist is not yet profiled. |
| claim_count_basis | claims carry an event identifier | unknown | `raw.eclipse_loss` has `lloydscatastrophecode`, `CATStartdate`, `CATEnddate` and `LossId`; whether these identify events for all claims is not yet profiled. |

## Not eligible (recorded, not proposed)
* seed_cargo_demo `fiscal_year_start`: project scope.
* seed_hull_demo `deductible_gross`: line_of_business scope for marine_hull, not marine_cargo.

## Lessons that apply
| project | lesson | step | what happened | fix | scope |
|---|---|---|---|---|---|
| seed_cargo_demo | Confirm the premium basis before profiling | Session 02 research and Gate 1 | Profiling ran on written premium before the owner chose earned premium, so it was redone. | Ask the earned or written question in the first Gate 1 round. | general |
| seed_cargo_demo | Check currency mixing early | Control profiling in wave d1 | Totals did not reconcile because amounts in several currencies were summed. | Profile the currency column first and convert before reconciling. | line_of_business (marine_cargo) |

Not applied: seed_hull_demo "Deductibles change the claim totals" (line_of_business, marine_hull).

## Use in this build
* Gate 1 should ask the premium basis first (earned, written, deposit or final adjusted); this matches the request's key decision "final adjusted vs deposit premium" and lesson 1.
* Profiling should check the currency columns and `raw.fx_rates` before any total is reconciled (lesson 2).
* `net_of_reinsurance` should not be proposed as the answer to the request's gross vs net question; that question is about recoveries.

## Sources
* Published `Decisions:` Pages of seed_cargo_demo and seed_hull_demo (Pages domain and its parent).
* `LESSONS.md` files of seed_cargo_demo and seed_hull_demo in the precedents lessons directory.
