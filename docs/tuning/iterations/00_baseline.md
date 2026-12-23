# Tuning iteration 0: baseline

| Metric | Value |
|---|---|
| Eval run | 01f1fe910f1a1ae195523e756e1a8856 |
| Started | 2026-12-23T05:24:00.150306+00:00 |
| Tuning accuracy | 73.4% (94/128) |
| Holdout accuracy | 79.1% (34/43) |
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
| a-060 | How did euro statement incurred change from underwriting year 2023 to 2024? | yes | no | no |  |
| x-027 | As at which valuation date are the claim balances held, and do the claims and loss ratio data use the same date? Show... | yes | no | no |  |
| x-047 | What share of total written premium comes from clients that currently have at least one open claim? | yes | no | no |  |
| x-009 | Who are the five clients with the most written premium, and how many claims has each of them made? | yes | no | no |  |
| x-005 | Per underwriting year, how many claims have a general average section and what is the general average loss ratio? | yes | no | no |  |
| x-022 | For policies matched to a client by insured name rather than through claims, how much premium was written and how man... | yes | no | no |  |
| a-023 | Which rate date is used to convert claim amounts to US dollars? | yes | no | no |  |
| x-004 | Which clients run a loss ratio above 10%, and how many open claims does each of them have? | yes | no | no |  |
| b-121 | What valuation date are the policy loss figures stated at? | yes | no | no |  |
| b-112 | Which ten clients bring in the most premium, and what is their gross loss ratio? | yes | no | no |  |
| x-031 | How many open claims are there per policy written, by underwriting year? | yes | no | no |  |
| a-037 | What fraction of gross incurred in USD has already been paid, by underwriting year? | yes | no | no |  |
| x-028 | Which FX rate type and rate date convert the claims to dollars, and which currency is the premium charged in? | yes | no | no |  |
| x-035 | List any client, year and currency where the client statement incurred is off from the claims data by more than one u... | yes | no | yes |  |
| x-048 | For each way a policy was attributed to a client, what is the loss ratio and how many claims do the attributed client... | yes | no | no |  |
| b-013 | What share of client statement incurred is still outstanding in each currency? | yes | no | no |  |
| x-039 | Do the general average paid amounts agree between the loss ratio data and the claims data for each underwriting year? | yes | no | no |  |
| b-014 | On the client statement, what fraction of USD incurred has been paid for each underwriting year? | yes | no | no |  |
| x-024 | Using our share of premium, what is the net incurred to premium ratio for each underwriting year? | yes | no | no |  |
| x-043 | Year by year, how does the sterling incurred on the client statement compare with the written premium? | yes | no | no |  |
| a-050 | How many distinct claims have a cargo section, an expenses section and a general average section? | yes | no | no |  |
| x-040 | Which client has the largest case reserve in dollars, and how much premium did that client's policies write? | yes | no | no |  |
| x-037 | Have any salvage or subrogation amounts been booked against the clients on the client statement? Show recoveries by c... | yes | no | no |  |
| a-017 | What is gross incurred in USD by underwriting year if we leave out general average? | yes | no | no |  |
| b-114 | Compare premium, incurred and loss ratio for broker offices against end clients. | yes | no | no |  |
| a-073 | What does the client statement show as paid in US dollar amounts for Prairie Grain Co? | yes | no | no |  |
| x-020 | How much premium has been written for underwriting year 2026 so far, and how many claims have come in against it? | yes | no | no |  |
| x-042 | For each insured, how much case reserve is held in dollars against how much GWP? | yes | no | no |  |
| x-033 | By underwriting year, compare the average premium per policy with the average size of a claim. | yes | no | no |  |
| x-002 | By underwriting year, show written premium next to USD incurred losses and the average claim size. | yes | no | no |  |
| x-030 | For each section of the open claims (cargo, expenses, general average), how much is outstanding in USD and how much p... | yes | no | no |  |
| a-035 | What share of total gross incurred in USD comes from general average? | yes | no | no |  |
| x-019 | Per underwriting year, give the number of policies, the number of claims on the client statement and the number of di... | yes | no | no |  |
| a-018 | Compare gross incurred in USD for broker office parties versus end clients. | yes | no | no |  |

## Scoring definition (quoted from the `benchmark.py` docstring, SDK 0.1.14)

> Scoring definition
> ------------------
>
> Each fallback question (``run_benchmark``) is asked once, in its own Genie
> conversation (``ws.genie.start_conversation_and_wait``), at most
> ``max_workers`` at a time; HTTP 429 and 5xx responses are retried with
> exponential backoff (``_with_backoff``). Per result:
>
> * **sql_generated**: the answer has a query attachment with non-empty SQL.
> * **sql_succeeded**: SQL was generated and its query result
>   (``ws.genie.get_message_attachment_query_result``) has statement state
>   ``SUCCEEDED``.
> * **matches_expected**: ``None`` when the question has no expectation, or has
>   only ``expected_sql`` and no ``warehouse_id`` was given (not evaluated).
>   Otherwise ``False`` unless the SQL succeeded and:
>
>   * ``expected_answer`` is a scalar: some cell of the first result row equals
>     it;
>   * ``expected_answer`` is a list: the result rows equal the expected rows as a
>     multiset (row order ignored; a scalar list item is a one-column row);
>   * ``expected_sql`` (evaluated on ``warehouse_id``): the result rows equal the
>     expected query's rows as a multiset.
>
>   When both are given, ``expected_answer`` is used. Values are compared after
>   normalization: numbers with relative tolerance 1e-4 (absolute 1e-6), other
>   values as trimmed, case-insensitive strings, ``NULL`` as ``None``.
> * **unit_mismatch**: the result is not a match, but would be if the expected
>   ratio were multiplied by 100 or divided by 100 (a 0-1 ratio returned as a
>   percentage, or the reverse). Ratio expectations are: a scalar of a
>   ``type:ratio`` question or any non-integral scalar; for row expectations, the
>   non-integral numeric cells. A unit mismatch still counts as a miss.
> * **needs_review** (evaluation runs only): Genie could not grade the answer;
>   it counts as not matched and is listed in ``EvalRun.needs_review``.
>
> Summary counts: ``total``, ``sql_generated``, ``sql_succeeded``,
> ``with_expectations`` (results whose ``matches_expected`` is not ``None``),
> ``matches_expected``, ``errors``, ``unit_mismatch``, ``needs_review``.
>
> **accuracy** = ``matches_expected / with_expectations`` when
> ``with_expectations > 0`` (``accuracy_basis = "expected"``), else
> ``sql_succeeded / total`` (``accuracy_basis = "succeeded"``); 0.0 for an empty
> run. The tuning gate is ``accuracy >= 0.70`` (``ACCURACY_GATE``). Per split,
> ``Summary.tuning`` and ``Summary.holdout`` are ``{n, correct, accuracy}`` over
> the results with expectations in that split (``accuracy`` 0.0 when ``n`` is 0).

This baseline used an evaluation run (`run_eval`), so `matches_expected` is Genie's own grade (assessment GOOD/BAD); the multiset rule above applies to the `run_benchmark` fallback, which was not needed.

## unit_mismatch

None (0 results).

## needs_review

* x-035 (tuning split; Genie could not grade it, counted as not matched)

## Breakdown (tuning split)

| Metric view | n | correct | accuracy | delta |
|---|---|---|---|---|
| cross_view | 43 | 22 | 0.512 | — |
| mv_marine_cargo_loss_ratio_claims | 35 | 29 | 0.829 | — |
| mv_marine_cargo_loss_ratio_client_statement | 29 | 25 | 0.862 | — |
| mv_marine_cargo_loss_ratio_policy_loss_ratio | 21 | 18 | 0.857 | — |

| Type | n | correct | accuracy | delta |
|---|---|---|---|---|
| breakdown | 12 | 9 | 0.750 | — |
| cross_view | 43 | 22 | 0.512 | — |
| edge | 11 | 10 | 0.909 | — |
| filter | 15 | 13 | 0.867 | — |
| ratio | 12 | 8 | 0.667 | — |
| simple | 10 | 9 | 0.900 | — |
| synonym | 14 | 14 | 1.000 | — |
| time | 11 | 9 | 0.818 | — |

## Question movement (tuning split)

| Fixed | Regressed | Still failing |
|---|---|---|
| — (baseline) | — (baseline) | 34 tuning failures, listed above |

## Benchmark defects

Reported to the owner, not tuned (benchmark questions are frozen): a-023, a-050, b-121. Details in `docs/tuning/tuning_plan_01.md`.

## Evaluation method

eval run 01f1fe910f1a1ae195523e756e1a8856 (Genie evaluation runs API, space 01f1fe8c7eff112eaa2e7537beb90e49, started 2026-12-23T05:24:00.150306+00:00, after the build run start 2026-12-23T03:57:06Z). All 171 questions (128 tuning, 43 holdout) were loaded into the space's benchmarks; holdout is reported as numbers only.
