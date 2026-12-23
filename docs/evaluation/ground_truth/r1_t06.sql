-- Report R1 (Portfolio Underwriting Manager), turn 06
-- Question: How many policies were written in each underwriting year?
SELECT underwriting_year, COUNT(DISTINCT policy_id) AS policy_count
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.dim_policy
GROUP BY underwriting_year
ORDER BY underwriting_year
