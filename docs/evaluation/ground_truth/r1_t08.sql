-- Report R1 (Portfolio Underwriting Manager), turn 08
-- Question: Show the paid loss ratio by underwriting year.
SELECT underwriting_year, SUM(paid_usd) / SUM(gross_premium_usd) AS paid_loss_ratio
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio
GROUP BY underwriting_year
ORDER BY underwriting_year
