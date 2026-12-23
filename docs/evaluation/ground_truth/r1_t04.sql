-- Report R1 (Portfolio Underwriting Manager), turn 04
-- Question: Break the gross loss ratio down by underwriting year.
SELECT underwriting_year, SUM(incurred_gross_usd) / SUM(gross_premium_usd) AS gross_loss_ratio
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio
GROUP BY underwriting_year
ORDER BY underwriting_year
