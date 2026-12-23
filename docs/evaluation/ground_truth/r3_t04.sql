-- Report R3 (Client Account Executive), turn 04
-- Question: How many policies does client party 1 have?
SELECT COUNT(*) AS policy_count
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.dim_policy
WHERE client_party_id = 1
