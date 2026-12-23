# Gate 3 acceptance review, round 1: loss_ratio_marine_cargo

Session 27 (wave a1), build run 773534597223331, 2026-12-23. Domain `marine_cargo_loss_ratio`, bundle target `dev`, SDK 0.1.14.

This round asks the business owners to accept the build: the metric views, glossary Pages and Genie Agent described below. Answer every question in `questions.yaml`, then fill in `sign_off`.

**These scores are build checks, not client results.** The benchmark and the report simulation ran on the development copy of the data (`dev` target), with questions and expected answers written by the build. They show the semantic layer answers the questions it was built for on this data; they are not a measure of accuracy on the client's production data.

## What was built

| Asset | Count | Detail | Evidence |
|---|---|---|---|
| Lakeflow pipeline (transform and published tables) | 1 | `[dev ethan_lee] loss_ratio_marine_cargo_pipeline`, published schema `dev_ethan_lee_published_v2`; published tables reconcile 220/220 keys to the client incurred claims control | `reviews/gate2-data/round-1/` |
| Metric views | 3 | `mv_marine_cargo_loss_ratio_claims` (31 columns), `mv_marine_cargo_loss_ratio_client_statement` (8), `mv_marine_cargo_loss_ratio_policy_loss_ratio` (30); registered, smoke and cardinality tests pass | `docs/registration/registration_results.md` |
| UC Pages (project domain) | 23 | One per project glossary term, status DRAFT | `docs/pages/pages_results.md` |
| UC Pages (shared domain) | 16 | Shared glossary terms, status DRAFT, owner wording unchanged | `docs/pages/pages_results.md` |
| Genie Agent | 1 | `marine_cargo_loss_ratio_agent` over the 3 metric views; probe question answered with a SUCCEEDED query | `docs/deployment/deployment_results.md` |

All tuning was done in the metric views (40 comment changes over 6 iterations). The agent has no added instructions and no example SQL.

## Benchmark score per iteration

Benchmark: 171 questions (128 tuning, 43 holdout) in `docs/tuning/benchmark/`.

| Iteration | Label | Tuning accuracy | Holdout accuracy |
|---|---|---|---|
| 0 | baseline | 73.4% (94/128) | 79.1% (34/43) |
| 1 | tuning_plan_01 | 87.5% (112/128) | 79.1% (34/43) |
| 2 | tuning_plan_02 | 85.9% (110/128) | 79.1% (34/43) |
| 3 | tuning_plan_03 | 92.2% (118/128) | 79.1% (34/43) |
| 4 | tuning_plan_04 | 94.5% (121/128) | 79.1% (34/43) |
| 5 | tuning_plan_05 | 96.1% (123/128) | 76.7% (33/43) |
| 6 | tuning_plan_06 | 96.1% (123/128) | 76.7% (33/43) |

Tuning stopped after the maximum 6 iterations without reaching the asymptote: tuning accuracy plateaued (last deltas 1.56 and 0.0 pp, below the 1.71 pp threshold), and holdout is 2.33 pp (one question) below its best, above the 2.0 pp tolerance. The owner accepted this curve on 2026-12-23 in `docs/tuning/owner_acceptance.md`. Source: `docs/tuning/tuning_summary.md`.

## Remaining failures by class

Tuning split, after iteration 6 (5 of 128 failing). Holdout failures are not triaged, so that the holdout stays unseen.

| Class | Count | Question ids | Question in this round |
|---|---|---|---|
| benchmark defect | 4 | a-050, b-112, b-121, x-035 | one `finding` each |
| ambiguity | 0 | none | none |
| run variability | 1 | x-020 | none (see below) |

### Benchmark a-050

* Question: How many distinct claims have a cargo section, an expenses section and a general average section?
* Problem with the expectation: the wording asks for the claims that have all three sections (an intersection count), while the expected SQL returns a count per section.
* File: `docs/tuning/benchmark/group_a.yml`.

### Benchmark b-112

* Question: Which ten clients bring in the most premium, and what is their gross loss ratio?
* Problem with the expectation: it expects Client Name only, while x-009 and the client comments in the metric views expect Client ID with Client Name.
* File: `docs/tuning/benchmark/group_b.yml`.

### Benchmark b-121

* Question: What valuation date are the policy loss figures stated at?
* Problem with the expectation: the expected SQL adds Policy Count, which the question does not ask for.
* File: `docs/tuning/benchmark/group_b.yml`.

### Benchmark x-035

* Question: List any client, year and currency where the client statement incurred is off from the claims data by more than one unit.
* Problem with the expectation: the expected result is empty (the statement and the claims data agree on every key, see Gate 2), so the grader always marks it needs_review and it can never pass.
* File: `docs/tuning/benchmark/cross_view.yml`.

### Run variability x-020

* Question: How much premium has been written for underwriting year 2026 so far, and how many claims have come in against it?
* It failed at iteration 4, passed at iteration 5, and failed again at iteration 6, although plan 06 did not change the claims or policy loss ratio views (`docs/tuning/iterations/06.md`). Underwriting year 2026 has very little data, and the agent's SQL varies between runs. It is not classed ambiguity or benchmark defect, so it has no question; raise it under `other_changes` if you want it handled.

## Report simulation

Session 18 wrote 4 report personas with ground-truth SQL first, then asked each report's 8 turns in one Genie conversation per report, without reading the tuning files or the agent instructions. All 32 ground-truth queries ran SUCCEEDED. Source: `docs/evaluation/report_simulation_results.md`.

| Report | Persona | Turns | Score |
|---|---|---|---|
| R1 | Portfolio Underwriting Manager | 8 | 100.0% |
| R2 | Claims Manager | 8 | 100.0% |
| R3 | Client Account Executive | 8 | 75.0% |
| R4 | Finance and Reconciliation Analyst | 8 | 87.5% |
| Overall | | 32 | 90.6% (29/32) |

Three answers failed; each is a `finding` in this round.

### Report R3 t05

* Question: How many clients are broker offices?
* Ground truth: 3 (from the client dimension's broker-office flag). Agent answer: 0.
* The agent counted clients with the broker-office flag in the policy loss ratio view. That view only has clients that hold policies, and the benchmark data notes show the flag is false on every claim row, so broker-office clients appear to have no policies or claims and cannot be counted from the loss ratio views. This was not confirmed with a query in this session (no SQL here), hence the recommendation to investigate.
* Fix option: expose the client dimension (all clients, with the broker-office flag) in a metric view, for example a client count measure over every client, or accept that client counts outside the loss ratio book are out of scope.

### Report R3 t06

* Question: How many clients have policies but no claims at all?
* Ground truth: 1. Agent answer: 3.
* The agent counted clients with at least one claim-free policy (the per-policy Has Claims flag). The ground truth counts clients whose policies have no claims at all (claim count summed over all their policies is 0).
* Fix option: in `mv_marine_cargo_loss_ratio_policy_loss_ratio`, say in the Has Claims comment that it is per policy, and add a client-level measure (clients with no claims on any policy) so the client question has a direct answer.

### Report R4 t02

* Question: What FX rates to USD are used for GBP and EUR claims?
* Ground truth: EUR 1.09, GBP 1.27. Agent answer: rate type ECLIPSE, rate date 2026-11-30 and a claim count per currency, but no rate.
* The claims view exposes the rate type and rate date but not the rate to USD itself, so the agent could not return it.
* Fix option: add the FX rate to USD as a dimension of `mv_marine_cargo_loss_ratio_claims` (the rate already used for the USD amounts, one value per currency at the valuation date).

## Earlier gate answers that shaped the result

From `reviews/decisions.yaml`:

| Gate | Decision | Answer | Effect on what was built |
|---|---|---|---|
| 1 | source_table_scope | 8 tables included | Pipeline reads the curated claim layers, raw policy, FX and client tables |
| 1 | claim_amount_source | curated_financial_detail | Incurred, paid, outstanding come from curated financial detail; reproduces the control |
| 1 | general_average_split | interest_section_of_claim | Cargo, expenses and general average are sections of a claim (measures excluding general average) |
| 1 | underwriting_year_definition | policy_inception_year | Underwriting year is the policy inception year |
| 1 | client_grain | local_party | Client breakdowns use the local client party id |
| 1 | premium_client_attribution | claim_client_then_insured_name | Premium attributed by claim client, else insured name |
| 1 | precedent earned premium denominator | change | Written gross premium is the loss ratio denominator |
| 1 | earned_premium_source | not_available | No earned premium measures |
| 1 | precedent currency conversion, fx_rate_type, fx_rate_date | change, eclipse, valuation_date_as_of | Original currency kept and USD added at the claims system rate as of the valuation date |
| 1 | original_currency_loss_ratio | usd_ratio_with_original_amounts | Ratios in USD; loss amounts also in original currency |
| 1 | net_of_recoveries | gross_minus_recoveries | Net measures exist; recoveries are 0 today, so net equals gross |
| 1 | staging_claim_filter | follow_curated_layers | The 4 raw-only claims are left out |
| 1 | conveyance_source | proceed_without | No conveyance breakdown (known gap) |
| 1 | precedents carried over / not applicable | IBNR excluded; net of reinsurance and per-event claim count do not apply | No IBNR, reinsurance or per-event measures |
| 2 | control_client_incurred_claims | accept | Published tables accepted as reconciled (220/220 keys) |

## Publish Pages

The 23 project Pages and 16 shared Pages are DRAFT. Answering `yes` to `publish_pages` asks for the Pages to be published after sign-off. Publishing also makes this project's review decisions (`reviews/decisions.yaml`) available to future builds as precedents. `no` keeps everything DRAFT; `later` defers the decision without blocking sign-off.

## Other changes

Anything else you want changed before acceptance (for example x-020, a measure or a Page wording). Describe it in `other_changes`; the rework wave turns it into a request.

## How to answer

* `finding`: `accept` (no change), `fix` (the rework wave makes the change listed under `changes.fix`), or `investigate` (look into it before deciding; no build change in the rework wave).
* `choice`: one of the options, or `other` with a `note`.
* `sign_off.approve: true` accepts the build with these answers; answers that ask for a change are applied in waves r1 and r2 and come back as a short confirm round.
