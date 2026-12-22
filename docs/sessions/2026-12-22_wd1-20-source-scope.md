# Session 20 — Source Inventory and Scope Proposal (wave d1)

* **Status:** pass
* **Mode:** edit (allow_execute), hybrid workflow, branch `genie-build-development` (checked read-only via `.git/HEAD`)
* **Date:** 2026-12-22
* **Run:** 38903460339659 (first run, continuation 0)

## What was done

1. Read `PROJECT_MEMORY.md`, `docs/plans/INDEX.md`, plan 20, `docs/inputs_report.md`, `docs/plans/de_sources.json` and the session 01 summary. `reviews/decisions.yaml` does not exist yet, so no `source_table_scope` was pinned. No `hi_genie/` folder.
2. Profiled all 15 tables of the single system "Claims and policy sources" with read-only SQL on serverless: column counts and types (`information_schema.columns`, all match the inputs report), table type and `last_altered` (`information_schema.tables`), `count(*)`, single-column key tests (distinct = rows, no nulls) for every string/integer column, composite key tests for the tables without a single key, `min`/`max` of every date column, and aggregate distributions of low-cardinality code columns (interest, currency, rate type, status, line of business).
3. Request-specific checks (aggregates only): recovery measures non-zero counts, conveyance keyword counts in free-text descriptions, general average row counts by layer, raw vs staging anti-join count, premium completeness, client identifier counts.
4. Wrote `docs/scope/proposed_scope.md`: 8 include, 7 exclude, with layer, rows, keys and reason per table, duplicates across layers and 7 open questions.

## Findings

* Included: `transform.stg__eclipse_loss`, `transform.int__eclipse_claims_rebuilt`, `published.loss_claims`, `published.loss_claims_financial_detail`, `published.claim_policy`, `raw.pas_policy`, `raw.fx_rates`, `raw.client_party`.
* Excluded: `raw.eclipse_loss` (superseded by staging), `transform.int__eclipse_participations_rebuilt` (same grain as published financial detail), two report outputs (`claims_stats_policy_summary`, `claims_stats_claim_lines`) and three test metadata tables.
* General average exists only in the transform layer (`interest` = general average: 1,342 staging rows, 223 rows in `int__eclipse_claims_rebuilt`); the published claim lines report has 1 GA row.
* No conveyance column anywhere; all recovery measures are zero; premium is USD only; 82 raw Eclipse rows are not in staging. All raised as open questions for Gate 1.

## Decisions

* Layer preference: most curated layer with the needed columns; transform kept where published drops general average.
* Report outputs are excluded as inputs but suggested as Gate 2 cross-checks.

## Files modified

* `docs/scope/proposed_scope.md` — created

## Assets modified

None (read-only SQL).

## Checks

| Check | Result |
|---|---|
| Every table in `docs/inputs_report.md` (15) appears once with include/exclude and a reason | pass (re-read the written table: 15 rows, 8 include + 7 exclude) |
| Every row count and key claim comes from a query run this session | pass |
| No row-level values from sensitive columns (names, descriptions) | pass (only aggregate counts recorded) |

## Requests

None. Notes for later sessions: d2 session 04 should explain the 82-row raw vs staging gap and confirm `int__eclipse_claims_rebuilt` reproduces from staging; sessions 21/22 should prove which client identifier matches the control `client_id`.
