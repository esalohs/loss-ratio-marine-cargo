-- Report R3 (Client Account Executive), turn 07
-- Question: How many policies have no claims?
SELECT COUNT(*) AS policies_without_claims
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio
WHERE claim_count = 0
