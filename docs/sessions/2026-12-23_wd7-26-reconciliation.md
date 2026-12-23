# Session 26 (wave d7): reconciliation and Gate 2 review package

Run 221044510330591, mode edit (allow_execute), workflow hybrid, branch genie-build-development (checked: Git HEAD is on it). Plan: docs/plans/plans/26_reconciliation.md. Gate 2 round 1 (no earlier `reviews/gate2-data/round-*`), so no ledger edit. Read-only SQL on serverless; no Git commands; SDK 0.1.14 wheel installed (`__version__` 0.1.14) for schema validation only.

## Result

Control `client_incurred_claims` (authoritative) vs `crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss_by_client_year_currency`: 220 keys, 220 matched, 0 mismatched on any measure, 0 only in control, 0 only in published. Totals equal: incurred 24,668,994, paid 24,598,994, outstanding 70,000 (per currency EUR / GBP / USD also equal). Largest key difference 0.00.

No mismatch groups, so no mismatch finding. No expectation rejected rows (0 failed, 0 dropped, quarantine empty; equal to the design), so no expectation finding. The sheet has one `finding` (`control_client_incurred_claims`, recommended accept) with a `fix` change of kind pipeline.

## Files written

* docs/reconciliation/results.md (per-control summary, totals, SQL)
* docs/reconciliation/mismatches/client_incurred_claims.md (no groups; causes checked and ruled out)
* reviews/gate2-data/round-1/README.md
* reviews/gate2-data/round-1/questions.yaml

## Checks

* Tolerance rule tested on known cases (100 vs 102 mismatch, 100 vs 100.5 match, 10,000 vs 10,009 match, 10,000 vs 10,011 mismatch): pass.
* Reconciliation full outer join: 220/220 matched: pass.
* Independent cross-check through `claim_loss` (interest layer) at the control grain: 220/220 matched, 0 only on either side: pass.
* `questions.yaml` against `review_questions.schema.json` (jsonschema Draft 2020-12 with format checks): 0 errors; every answer and sign_off field null; evidence anchor `#control-reconciliation` exists in the README: pass.
* `wtw-agentic-de open-requests --gate data`: skipped (round 1, no previous Gate 2 round to resolve).

## Decisions and notes

* The control has no valuation date column; as_of 2026-12-20 is taken from the control declaration and the financials' valuation date in the design (informational, raised at Gate 1).
* Numbers are build checks on possibly development data.

## Requests

None.
