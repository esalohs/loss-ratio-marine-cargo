-- Report R4 (Finance and Reconciliation Analyst), turn 03
-- Question: What is the overall net loss ratio?
SELECT SUM(incurred_net_usd) / SUM(gross_premium_usd) AS net_loss_ratio
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio
