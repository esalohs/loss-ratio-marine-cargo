-- Report R1 (Portfolio Underwriting Manager), turn 05
-- Question: Which underwriting year has the highest gross loss ratio?
SELECT underwriting_year, SUM(incurred_gross_usd) / SUM(gross_premium_usd) AS gross_loss_ratio
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio
GROUP BY underwriting_year
ORDER BY gross_loss_ratio DESC
LIMIT 1
