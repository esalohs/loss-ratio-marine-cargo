# Tuning iteration 0: baseline

| Metric | Value |
|---|---|
| Eval run | 01f20094dd2b148cb75ccb566fe557ec |
| Started | 2026-12-25T18:56:16+00:00 |
| Tuning accuracy | 62.5% (70/112) |
| Holdout accuracy | 65.7% (23/35) |
| Next plan | docs/tuning/tuning_plan_01.md |
| Asymptote reached | no |
| Stop rule | 0 tuning plan(s) applied; the stop rule needs at least 3 |
| Last deltas (pp) | [] |
| Holdout gap (pp) | 0.0 |

## Changes

_None._

## Tuning failures

Holdout failures are not listed.

| ID | Question | SQL succeeded | Unit mismatch | Needs review | Error |
|---|---|---|---|---|---|
| b-105 | Which source tables did the excluded records come from, and how many from each? | yes | no | yes |  |
| x-027 | Which data quality rules hit which underwriting years, with the action taken, and what earned premium do those years ... | yes | no | yes |  |
| x-003 | Split each year's incurred losses by claim currency and express each currency's piece as a share of that year's earne... | yes | no | no |  |
| x-009 | How many data quality exceptions were logged in each underwriting year compared with the number of policies in that y... | yes | no | no |  |
| a-049 | Which checks failed, and what was the explanation for each? | yes | no | no |  |
| x-022 | Which insured clients have the largest incurred losses, and how much earned premium sits on the policies their claims... | yes | no | no |  |
| b-012 | For the years that are still developing, how much has been paid and how much is still held in case reserves? | yes | no | no |  |
| b-010 | Up to what date are premium earned and claims valued in these figures? | yes | no | no |  |
| a-046 | Which claims were flagged, and under which rule? | yes | no | yes |  |
| b-112 | Show me the records excluded and why, with the table and record they came from. | yes | no | no |  |
| x-016 | Per underwriting year, what is the average severity per claim and how many policies actually had a claim? | yes | no | no |  |
| b-034 | What is the loss ratio for the 2026 underwriting year, which has only just started? | yes | no | no |  |
| x-025 | By underwriting year, how big are allocated claims expenses on the policy book compared with paid plus outstanding in... | yes | no | no |  |
| x-028 | List every excluded or flagged record with its source table, the reason, and the policy reference it relates to. | yes | no | no |  |
| x-035 | For the two developing years, compare each year's earned premium with its incurred losses split by claim currency. | yes | no | no |  |
| a-044 | How many records were excluded in each underwriting year? | yes | no | yes |  |
| x-039 | Are there any policies where incurred on the policy book differs from the incurred summed from their claim records? | yes | no | no |  |
| x-029 | For claims that had a data quality exception, what incurred losses do they carry in the claim records? | yes | no | no |  |
| b-022 | Are there any underwriting years where the loss ratio cannot be calculated because earned premium is zero or negative? | yes | no | no |  |
| x-024 | For each underwriting year, give the IUMI-basis loss ratio and the number of claim financial positions behind it. | yes | no | no |  |
| a-043 | How do exceptions split between excluded and flagged? | yes | no | yes |  |
| a-042 | Which source tables did the removed records come from? | yes | no | yes |  |
| x-043 | Per underwriting year, how many records were flagged and how many excluded, next to the paid loss ratio? | yes | no | no |  |
| x-040 | In one table by underwriting year, give written premium, incurred losses from the claim records and the number of exc... | yes | no | no |  |
| x-014 | By claim currency, what is the average incurred per claim, and how does it compare with the average written premium p... | yes | no | no |  |
| b-033 | What is the number of claims per year of account? | yes | no | no |  |
| a-041 | Break down the data quality exceptions by rule. | yes | no | yes |  |
| x-033 | What is the loss ratio by class, and how many claims are open and closed within each class? | yes | no | no |  |
| x-038 | For mature and immature business, how much incurred is on open versus closed claims, as a share of earned premium? | yes | no | no |  |
| x-002 | Show me the loss ratio next to how many claims are still open for every underwriting year. | yes | no | no |  |
| b-110 | Are there any data quality exceptions on policy 12021, and which rules did it fail? | yes | no | yes |  |
| x-001 | For each underwriting year, does the number of claims on the policy book match the number of distinct claims in the c... | yes | no | no |  |
| b-116 | Which underwriting years have policies flagged for zero or negative earned premium? | yes | no | yes |  |
| a-025 | What are the case reserves for each year of account? | yes | no | no |  |
| b-107 | How many data quality exceptions are there in each underwriting year? | yes | no | yes |  |
| x-032 | For policies that incepted in 2025, show their start and end dates with how many claims and open claims each has. | yes | no | no |  |
| a-035 | For the single largest claim by incurred, what are its policy id and policy number? | yes | no | no |  |
| x-012 | Which ten policies carry the most incurred loss in the claim records, and what are their earned premium and loss ratio? | yes | no | no |  |
| x-006 | By underwriting year, reconcile case reserves between the policy view and the claim records. | yes | no | no |  |
| x-015 | What is the claim frequency per underwriting year, meaning distinct claims in the claim records divided by policies w... | yes | no | no |  |
| x-018 | Show the paid loss ratio for each year together with the paid amounts in original currency for each currency. | yes | no | no |  |
| a-045 | List the record ids and reasons for every record that was excluded. | yes | no | no |  |
