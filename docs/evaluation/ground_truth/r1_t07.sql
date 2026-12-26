-- r1_t07: How many policies were written in each underwriting year?
SELECT underwriting_year, count(DISTINCT policy_id) AS policy_count
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio
GROUP BY underwriting_year
ORDER BY underwriting_year
