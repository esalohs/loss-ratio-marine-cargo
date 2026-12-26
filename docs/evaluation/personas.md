# Report personas: marine_cargo_loss_ratio (session 18, wave 14)

Four analyst reports, 8 turns each. Each report is asked as one Genie conversation against the deployed agent `marine_cargo_loss_ratio_agent` (space id from `docs/deployment/deployment_results.md`). Ground truth for each turn is a read-only SQL file in `ground_truth/` over the published source tables `crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio` and `.claim_financials` (the `sdk_config.json` source schema), never the metric views. Questions were written from `docs/research/`, `docs/semantics/` and `docs/data_profiles/published/` only; no tuning file and no agent instruction was read.

Grading rule: a turn is correct when Genie returns a query result whose values match every ground-truth value (numbers within 0.5% relative or 0.01 absolute; ratios accepted as fractions or percentages; labels matched case-insensitively). Partial = some but not all values match (scored 0.5). Wrong = no match, no query result or an error (scored 0).

## R1: Head of Marine Cargo Underwriting (portfolio performance review)

Prepares the annual underwriting-year performance pack for the board.

| Turn | Question | Ground truth |
|---|---|---|
| t01 | What is the overall gross incurred loss ratio for the marine cargo portfolio? | r1_t01.sql |
| t02 | Show me the gross incurred loss ratio by underwriting year. | r1_t02.sql |
| t03 | Which underwriting year had the highest loss ratio, and what was it? | r1_t03.sql |
| t04 | What was the total earned premium in USD for each underwriting year? | r1_t04.sql |
| t05 | For underwriting year 2026, compare the written premium with the earned premium. | r1_t05.sql |
| t06 | What is the combined loss ratio across the mature underwriting years only, excluding the immature years? | r1_t06.sql |
| t07 | How many policies were written in each underwriting year? | r1_t07.sql |
| t08 | Now show the paid loss ratio by underwriting year. | r1_t08.sql |

## R2: Marine Claims Manager (claims inventory review)

Reviews the claims book, reserves and the largest losses.

| Turn | Question | Ground truth |
|---|---|---|
| t01 | How many claims do we have in total? | r2_t01.sql |
| t02 | Break the claim count down by claim status. | r2_t02.sql |
| t03 | What is the total outstanding reserve in USD? | r2_t03.sql |
| t04 | What is the total paid loss amount in USD? | r2_t04.sql |
| t05 | How many claims are there per underwriting year? | r2_t05.sql |
| t06 | List the top 5 claims by incurred amount in USD. | r2_t06.sql |
| t07 | What is the average incurred loss per claim in USD? | r2_t07.sql |
| t08 | What are total recoveries in USD? | r2_t08.sql |

## R3: Finance Analyst (currency exposure)

Explains the currency mix of losses for the finance close.

| Turn | Question | Ground truth |
|---|---|---|
| t01 | Show incurred losses in USD by original claim currency. | r3_t01.sql |
| t02 | How many claims are there in each currency? | r3_t02.sql |
| t03 | What is the total incurred amount for GBP claims, in original currency and in USD? | r3_t03.sql |
| t04 | What share of total incurred losses in USD comes from claims denominated in USD? | r3_t04.sql |
| t05 | Show paid losses in USD by currency. | r3_t05.sql |
| t06 | Show outstanding reserves in USD by currency. | r3_t06.sql |
| t07 | For underwriting year 2021, show incurred losses in USD by currency. | r3_t07.sql |
| t08 | Which currency had the highest incurred losses in USD for underwriting year 2024? | r3_t08.sql |

## R4: Account Executive (policy and client review)

Prepares renewal conversations: worst policies and clients, claim frequency, expenses.

| Turn | Question | Ground truth |
|---|---|---|
| t01 | How many policies have no claims? | r4_t01.sql |
| t02 | List the top 5 policies by incurred losses in USD, with their policy numbers. | r4_t02.sql |
| t03 | Which policy has the highest loss ratio, and what is that loss ratio? | r4_t03.sql |
| t04 | How many distinct clients have claims? | r4_t04.sql |
| t05 | Which 5 clients have the highest incurred losses in USD? | r4_t05.sql |
| t06 | What is the average earned premium per policy for underwriting year 2024? | r4_t06.sql |
| t07 | What are the total allocated claims expenses (ACE) in USD by underwriting year? | r4_t07.sql |
| t08 | How many policies have more than 2 claims? | r4_t08.sql |
