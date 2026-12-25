# Session 22: Cross-system join proofs — wave d2 (run 909590391155733)

## Summary

No cross-system joins exist to prove. `docs/plans/de_sources.json` declares one source system (`Claims and policy sources`), and all 6 included tables in `docs/scope/proposed_scope.md` belong to it, so every join among them is within-system (session 04). I verified each included table's primary key and row count with exact queries (0 duplicates, 0 nulls) and wrote `join_proofs.md` and `joins.json` with 6 tables and 0 joins. Same outcome as the earlier build (run 38903460339659).

SDK installed from the released wheel: `__version__` 0.1.16.

## Changes

### Files
* `docs/joins/join_proofs.md` — created (result, verified table keys and row counts, query, notes)
* `docs/joins/joins.json` — created (6 tables, `joins: []`, produced_by session 22)

### Assets
None (read-only SQL on serverless).

## Checks

| Check | Result |
| --- | --- |
| Branch `genie-build-development-v4` (repo API, read-only) | pass |
| Every candidate cross-system join has numbers and SQL | pass (0 candidates: one declared system) |
| many_to_many joins have a resolution | pass (none) |
| No row-level sensitive values | pass (counts only) |
| `joins.load(docs/joins/joins.json)` | pass (SDK 0.1.16; 6 tables, 0 joins) |
| joins.json matches join_proofs.md | pass (both no joins, same 6 tables) |

## Decisions and notes

* Table roles in joins.json: pas_policy, loss_claims, loss_claims_financial_detail = fact; claim_policy, client_party = dimension; fx_rates = reference; layer `source`. Session 04 may word role/grain differently.
* Gate 1 question for the owners: PAS and Eclipse-derived tables are grouped as one system. If they should be separate, splitting `sources.systems` in project.yaml would make `claim_policy.pas_policy_id -> pas_policy.policy_id` a cross-system join.
* Session 21's request (`eclipse_loss.GlobalClientId -> client_party.global_party_id`, 1001 fans out to two parties) is not cross-system and eclipse_loss is excluded; left for session 04 if brought back into scope.

## Requests

None.
