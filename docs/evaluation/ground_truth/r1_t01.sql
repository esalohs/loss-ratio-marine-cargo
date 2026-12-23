-- Report R1 (Portfolio Underwriting Manager), turn 01
-- Question: What is the total gross written premium in USD across all marine cargo policies?
SELECT SUM(gross_premium_usd) AS total_gross_premium_usd
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio
