# Cross-system join proofs — loss_ratio_marine_cargo

Session 22 (wave d2), run 909590391155733, 2026-12-25. Read-only SQL on serverless, exact counts on full tables.

## Result

**No cross-system joins.** `docs/plans/de_sources.json` (from project.yaml) declares one source system, `Claims and policy sources` (schemas `crb_we_di_dev.raw`, `.transform`, `.published`), and all 6 tables marked include in `docs/scope/proposed_scope.md` belong to it. A join between two of them is a within-system join, owned by session 04 (`docs/data_profiles/joins.json`). This file and `docs/joins/joins.json` therefore list no joins.

| left | right | keys | normalisation | match_rate | left_orphans | right_orphans | cardinality | query_used |
|---|---|---|---|---|---|---|---|---|
| (none) | | | | | | | | |

## Included tables (verified by query)

| table | system | primary key | rows | duplicates / nulls on key |
|---|---|---|---|---|
| crb_we_di_dev.raw.pas_policy | Claims and policy sources | `policy_id` | 219 | 0 / 0 |
| crb_we_di_dev.published.claim_policy | Claims and policy sources | `claim_policy_id` | 219 | 0 / 0 |
| crb_we_di_dev.published.loss_claims | Claims and policy sources | `claim_id` | 223 | 0 / 0 |
| crb_we_di_dev.published.loss_claims_financial_detail | Claims and policy sources | `loss_claims_financial_detail_id` | 447 | 0 / 0 |
| crb_we_di_dev.raw.client_party | Claims and policy sources | `party_id` | 48 | 0 / 0 |
| crb_we_di_dev.raw.fx_rates | Claims and policy sources | (`currency_code`, `rate_type`, `effective_date`) | 30312 | 0 / 0 |

Query used (one branch per table, combined with UNION ALL):

```sql
SELECT 'crb_we_di_dev.raw.pas_policy' t, COUNT(*) n, COUNT(DISTINCT policy_id) k, COUNT_IF(policy_id IS NULL) nulls
FROM crb_we_di_dev.raw.pas_policy
-- same shape for claim_policy (claim_policy_id), loss_claims (claim_id),
-- loss_claims_financial_detail (loss_claims_financial_detail_id), client_party (party_id),
-- fx_rates (COUNT(DISTINCT currency_code, rate_type, effective_date))
```

## Notes for Gate 1 and session 23

* The included tables come from two originating applications (PAS for `pas_policy`; Eclipse-derived published tables for claims), but project.yaml groups them as one system. If the owners want PAS and Eclipse treated as separate systems, split `sources.systems` in project.yaml and rerun; the PAS-to-claims link (`claim_policy.pas_policy_id -> pas_policy.policy_id`) would then become a cross-system join here.
* Session 21 asked for the cardinality of `eclipse_loss.GlobalClientId -> client_party.global_party_id` (1001 maps to parties 1 and 101). `raw.eclipse_loss` is excluded in the proposed scope and is in the same system, so it is not proven here; it is a within-system question for session 04 if eclipse_loss is brought back into scope.
* The control `client_incurred_claims` is not a source system; its key mapping is in `docs/reconciliation/controls/client_incurred_claims.md`.
* No candidate data gaps from cross-system joins.
* No row-level values were read; counts only.
