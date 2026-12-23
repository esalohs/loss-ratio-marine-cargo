-- Report R4 (Finance and Reconciliation Analyst), turn 07
-- Question: Show net incurred loss excluding general average in USD by underwriting year.
SELECT underwriting_year, SUM(incurred_net_ex_ga_usd) AS incurred_net_ex_ga_usd
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio
GROUP BY underwriting_year
ORDER BY underwriting_year
