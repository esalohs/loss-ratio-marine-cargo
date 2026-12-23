-- Report R3 (Client Account Executive), turn 03
-- Question: What is the gross loss ratio for client party 1?
SELECT SUM(incurred_gross_usd) / SUM(gross_premium_usd) AS gross_loss_ratio
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio
WHERE client_party_id = 1
