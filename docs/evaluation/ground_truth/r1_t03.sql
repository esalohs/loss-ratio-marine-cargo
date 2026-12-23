-- Report R1 (Portfolio Underwriting Manager), turn 03
-- Question: What is the overall gross loss ratio?
SELECT SUM(incurred_gross_usd) / SUM(gross_premium_usd) AS gross_loss_ratio
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio
