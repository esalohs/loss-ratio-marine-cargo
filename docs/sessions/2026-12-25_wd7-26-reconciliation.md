# Session 26 (wave d7): Reconcile against controls; Gate 2 review package

Run: 162490894450534 (job 748118729338354, task wd7_session), continuation 0. Mode: edit (allow_execute). Branch genie-build-development-v4 (checked read-only with `git rev-parse`). No Git writes. Read-only SQL only.

## Result
Pass. Gate 2 round 1 (no earlier Gate 2 round, so there was nothing to record in the ledger and no requests to resolve).

## Reconciliation (development data; build checks only)
* client_incurred_claims (authoritative, tolerance relative 0.001 / absolute 1.0, native currency, as_of 2026-12-20) against `claim_financials` grouped by client_party_id, underwriting_year, currency_code: 220 control keys, 220 published keys, 220 matched on all three measures, 0 mismatched, 0 missing on either side, largest difference 0.00.
* Totals by currency equal (incurred EUR 1,225,526 / GBP 1,683,995 / USD 21,759,473).
* All 447 `claim_financials` rows valued 2026-12-20; 0 null keys. `excluded_records` 0 rows.
* Cross-check by a second method (pandas outer merge against `transform.t_claim_financial`): 220 both, 0 one-sided, 0 difference.
* Expectation rejections: 0 on all 22, as session 25 reported (`data-pipelines/RUN_NOTES.md`); not re-counted.

## Decisions
* No mismatch groups and no rejections above the design, so `questions.yaml` has `questions: []` (schema allows it). I did not invent findings. The reviewer only signs off.

## Files
* `docs/reconciliation/results.md` (new)
* `docs/reconciliation/mismatches/client_incurred_claims.md` (new)
* `reviews/gate2-data/round-1/README.md` (new)
* `reviews/gate2-data/round-1/questions.yaml` (new)
* `reviews/decisions.yaml`: not changed (round 1).

## Checks
* Reconciliation SQL: pass (220/220 matched).
* Cross-check via transform table: pass.
* `questions.yaml` against SDK 0.1.16 `review_questions.schema.json` (jsonschema Draft 2020-12): pass.
* `wtw-agentic-de review --gate data --no-git`: only the 3 `sign_off` fields are open (expected while answers are null); exit 1 for that reason.
* `open-requests --gate data`: not applicable in round 1 (skipped).

## Requests
None.
