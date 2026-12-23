-- Report R3 (Client Account Executive), turn 06
-- Question: How many clients have policies but no claims at all?
SELECT COUNT(*) AS clients_with_policies_no_claims
FROM (
  SELECT client_party_id
  FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio
  GROUP BY client_party_id
  HAVING SUM(claim_count) = 0
)
