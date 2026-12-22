# Cross-System Join Proofs — loss_ratio_marine_cargo

Session 22 (wave d2), run 38903460339659, 2026-12-22. Read-only SQL on serverless.

## Result

**No cross-system joins exist in this project.** `project.yaml` `sources.systems` (and `docs/plans/de_sources.json`) declares a single source system, `Claims and policy sources`, and all 8 tables marked include in `docs/scope/proposed_scope.md` belong to it. Every join between them is therefore `within_system` and is proven by session 04 in `docs/data_profiles/data_model_summary.md` and `docs/data_profiles/joins.json`.

| left | right | keys | normalisation | match_rate | left_orphans | right_orphans | cardinality | query_used |
|---|---|---|---|---|---|---|---|---|
| (none) | | | | | | | | |

`docs/joins/joins.json` holds the same result as data: the 8 included tables and an empty `joins` list.

## Included tables (verified this session)

Row counts and primary keys from one exact query per table on the full table: `SELECT count(*), count(DISTINCT struct(<key>)), sum(<any key column IS NULL>) FROM <table>`. Every key below has distinct = rows and 0 nulls.

| table | system | primary key | rows |
|---|---|---|---|
| `crb_we_di_dev.transform.stg__eclipse_loss` | Claims and policy sources | `LossId` | 4,471 |
| `crb_we_di_dev.transform.int__eclipse_claims_rebuilt` | Claims and policy sources | (`BrokerClaimNumber`, `CurrencyCode`, `interest`) | 670 |
| `crb_we_di_dev.published.loss_claims` | Claims and policy sources | `claim_id` | 223 |
| `crb_we_di_dev.published.loss_claims_financial_detail` | Claims and policy sources | `loss_claims_financial_detail_id` | 447 |
| `crb_we_di_dev.published.claim_policy` | Claims and policy sources | `claim_policy_id` | 219 |
| `crb_we_di_dev.raw.pas_policy` | Claims and policy sources | `policy_id` | 219 |
| `crb_we_di_dev.raw.fx_rates` | Claims and policy sources | (`currency_code`, `rate_type`, `effective_date`) | 30,312 |
| `crb_we_di_dev.raw.client_party` | Claims and policy sources | `party_id` | 48 |

## Notes for Gate 1 (session 23)

* The single declared system spans several upstream applications (Eclipse claims movements, the policy admin system `pas_policy`, the client party list and FX rates). If the owners want those treated as separate source systems, `project.yaml` `sources.systems` must be split and this session re-run; the joins between them would then move from session 04 to here. Until then, the claim-to-policy (`claim_policy.pas_policy_id`), claim-to-client (`loss_claims.client_party_id` / Eclipse `GlobalClientId` via `client_party.global_party_id`) and FX as-of joins are within-system and owned by session 04.
* The reconciliation control `client_incurred_claims` is not a source system; its key mapping to the sources (client id = `client_party.party_id`, 43/43; full composite key 220/220 through the party mapping) is proven by session 21 in `docs/reconciliation/controls/client_incurred_claims.md`.
* No failed joins and no `many_to_many` joins to resolve in this file.
* No row-level values were read or recorded; only counts.
