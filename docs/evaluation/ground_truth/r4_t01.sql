-- r4_t01: How many policies have no claims?
SELECT count(*) AS policies_without_claims
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio
WHERE claim_count = 0
