# Gate 2 (data), round 1: loss_ratio_marine_cargo

Build run 162490894450534, session 26 (wave d7), 2026-12-25. Read-only checks on the published tables in `crb_we_marine_uat.dev_ethan_lee_marine_cargo_published` (pipeline update `918c1a8e-1742-44de-9236-d88d39e36a70`). These may be development data: the numbers are build checks, not client results.

## Summary

The published tables reproduce the authoritative control exactly. There is no mismatch and no expectation rejection, so `questions.yaml` has no findings. To pass the gate, review this evidence, set `sign_off` (`approve: true`, your name, the date as a quoted string), commit, push and run `wtw-agentic-de continue`. To ask for a change anyway, set `approve: false` and tell the build owner what to change.

## Control reconciliation

<a id="control-reconciliation"></a>

| Control | Authority | Control keys | Published keys | Matched | Mismatched (incurred / paid / outstanding) | Missing in published | Missing in control |
| --- | --- | --- | --- | --- | --- | --- | --- |
| client_incurred_claims | authoritative | 220 | 220 | 220 | 0 / 0 / 0 | 0 | 0 |

* Tolerance relative 0.001 or absolute 1.0, whichever is larger; native currency; largest difference on any key 0.00.
* Totals by currency are equal on both sides: incurred EUR 1,225,526 / GBP 1,683,995 / USD 21,759,473; paid EUR 1,225,526 / GBP 1,663,995 / USD 21,709,473; outstanding EUR 0 / GBP 20,000 / USD 50,000.
* All 447 `claim_financials` rows are valued 2026-12-20, the control's as_of.
* A second comparison against `transform.t_claim_financial` gave the same result (220 keys on both sides, 0 differences).

Per-control detail and SQL: `docs/reconciliation/results.md` and `docs/reconciliation/mismatches/client_incurred_claims.md`.

## Data quality

<a id="data-quality"></a>

* All 22 design expectations report 0 failed and 0 dropped records, the same as the design (session 25, `data-pipelines/RUN_NOTES.md`).
* `excluded_records`: 0 rows (counted by session 26). Quarantine tables: 0 rows each (session 25).
* No `build.pipeline_budget` is set, so counts are reported, not enforced.

## Previous requests

Round 1: there is no earlier Gate 2 round, so there are no requests to report.
