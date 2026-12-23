-- Report R1 (Portfolio Underwriting Manager), turn 02
-- Question: And what is the total gross incurred loss in USD?
SELECT SUM(incurred_gross_usd) AS total_incurred_gross_usd
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio
