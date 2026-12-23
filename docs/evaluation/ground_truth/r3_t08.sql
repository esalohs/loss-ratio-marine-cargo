-- Report R3 (Client Account Executive), turn 08
-- Question: What is the average gross premium per policy in USD?
SELECT AVG(gross_premium_usd) AS avg_gross_premium_usd
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio
