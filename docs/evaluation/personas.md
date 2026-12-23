# Report personas: marine_cargo_loss_ratio independent report simulation

Session 18 (wave 14), build run 773534597223331. Written before any report was run, from docs/research, docs/semantics and docs/data_profiles only (no docs/tuning file and no agent instructions were read).

Each report is asked as one Genie conversation against the deployed agent (space id from docs/deployment/deployment_results.md). Every turn has a pre-registered ground-truth query in `ground_truth/<report>_<turn>.sql`, written over the published source tables in `crb_we_marine_uat.dev_ethan_lee_published_v2` (not the metric views).

## R1: Portfolio Underwriting Manager
Reviews the cargo book by underwriting year for the annual renewal strategy.

| Turn | Question |
|---|---|
| t01 | What is the total gross written premium in USD across all marine cargo policies? |
| t02 | And what is the total gross incurred loss in USD? |
| t03 | What is the overall gross loss ratio? |
| t04 | Break the gross loss ratio down by underwriting year. |
| t05 | Which underwriting year has the highest gross loss ratio? |
| t06 | How many policies were written in each underwriting year? |
| t07 | How many distinct claims are there per underwriting year? |
| t08 | Show the paid loss ratio by underwriting year. |

## R2: Claims Manager
Monitors open claims, reserves and general average exposure.

| Turn | Question |
|---|---|
| t01 | How many claims are open and how many are closed? |
| t02 | What is the total outstanding reserve in USD? |
| t03 | Split gross incurred loss in USD by interest (cargo, expenses, general average). |
| t04 | What is the gross loss ratio excluding general average? |
| t05 | What is the total general average incurred loss in USD? |
| t06 | How many claims have a non-zero general average amount? |
| t07 | Show gross incurred loss by claim currency, in the original currency. |
| t08 | List the top 5 claims by gross incurred loss in USD. |

## R3: Client Account Executive
Prepares client stewardship reviews.

| Turn | Question |
|---|---|
| t01 | How many clients have at least one policy? |
| t02 | Who are the top 5 clients by gross incurred loss in USD? Show the client party id. |
| t03 | What is the gross loss ratio for client party 1? |
| t04 | How many policies does client party 1 have? |
| t05 | How many clients are broker offices? |
| t06 | How many clients have policies but no claims at all? |
| t07 | How many policies have no claims? |
| t08 | What is the average gross premium per policy in USD? |

## R4: Finance and Reconciliation Analyst
Reconciles claim totals to the client incurred claims control and checks currency treatment.

| Turn | Question |
|---|---|
| t01 | For underwriting year 2024, what are incurred claims in native currency, by currency? |
| t02 | What FX rates to USD are used for GBP and EUR claims? |
| t03 | What is the overall net loss ratio? |
| t04 | What are total recoveries in USD? |
| t05 | For underwriting year 2023, what are paid loss and gross incurred loss in USD? |
| t06 | What is the valuation date of the claims data? |
| t07 | Show net incurred loss excluding general average in USD by underwriting year. |
| t08 | Which underwriting year has the most claims in GBP, and how many? |

## Grading rule (pre-registered)
* pass (1.0): Genie returns a SUCCEEDED query whose result contains every ground-truth value (numbers within 0.5% relative, or 0.5 absolute for counts; ratios accepted as fraction or percent; labels such as years, currencies or ids must match).
* partial (0.5): the result contains the headline value(s) but misses part of a breakdown, or matches only after an obvious unit or rounding difference beyond tolerance.
* fail (0): no query, a failed query, or wrong values.
* Report score = mean of its turn scores; overall score = mean over all turns. Target 80% (recorded, not gated).
