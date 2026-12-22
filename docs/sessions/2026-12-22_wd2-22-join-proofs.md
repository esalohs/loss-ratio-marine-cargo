# Session 22 — Cross-system join proofs (wave d2)

* **Status:** pass
* **Mode:** edit (allow_execute), hybrid workflow, branch `genie-build-development` (checked read-only; working tree clean at start)
* **Date:** 2026-12-22
* **Run:** 38903460339659 (first run, continuation 0)
* **SDK:** 0.1.14 installed from the released wheel

## What was done

1. Read the manifest (wave d2, session 22), `PROJECT_MEMORY.md`, plan 22, `sdk_config.json`, `docs/plans/de_sources.json`, `project.yaml` `sources`, `docs/scope/proposed_scope.md`, the session 20 and 21 summaries and `docs/reconciliation/controls/`. No `hi_genie/` folder; `reviews/decisions.yaml` does not exist yet.
2. Candidate cross-system joins (task 1): `project.yaml` `sources.systems` declares one system, `Claims and policy sources`, and all 8 included tables belong to it. There are no tables of different source systems, so there are no cross-system joins. `joins.rule_problems` would reject a `cross_system` join between tables of the same system; those joins are session 04's (`within_system`).
3. Verified each included table's row count and primary key with one exact query on the full table (distinct = rows, 0 nulls for all 8): stg__eclipse_loss 4,471 (`LossId`), int__eclipse_claims_rebuilt 670 (BrokerClaimNumber, CurrencyCode, interest), loss_claims 223 (`claim_id`), loss_claims_financial_detail 447 (`loss_claims_financial_detail_id`), claim_policy 219 (`claim_policy_id`), pas_policy 219 (`policy_id`), fx_rates 30,312 (currency_code, rate_type, effective_date), client_party 48 (`party_id`).
4. Wrote `docs/joins/join_proofs.md` (empty join table with the reason, verified tables, Gate 1 notes) and `docs/joins/joins.json` (8 tables, `joins: []`).

## Decisions and assumptions

* Tables are listed with `layer: source` (they are inputs; the pipeline has not written anything yet) and the primary keys above. Session 04 runs in parallel; if its `layer`, `role` or `grain` wording differs, the integrator should align them (row counts and keys come from exact queries and should match).
* For Gate 1: if the owners want Eclipse, the policy admin system, client party and FX treated as separate systems, `project.yaml` `sources.systems` must be split and this session re-run.

## Files modified

* `docs/joins/join_proofs.md` — created
* `docs/joins/joins.json` — created

## Assets modified

None (read-only SQL).

## Checks

| Check | Result |
| --- | --- |
| Every candidate cross-system join has a row with numbers and the query | pass (0 candidates: one declared system) |
| Every many_to_many has a resolution note | pass (none) |
| No row-level values from sensitive columns | pass (counts only) |
| `joins.load("docs/joins/joins.json")` returns without error | pass (8 tables, 0 joins) |
| joins.json has the same joins as join_proofs.md | pass (both empty) |

## Requests

None.
