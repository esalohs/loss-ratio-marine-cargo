-- r4_t08: How many policies have more than 2 claims?
SELECT count(*) AS policies_with_more_than_2_claims
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio
WHERE claim_count > 2
