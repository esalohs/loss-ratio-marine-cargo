-- r1_t02: Show me the gross incurred loss ratio by underwriting year.
SELECT underwriting_year, sum(incurred_usd) / nullif(sum(earned_premium_usd), 0) AS gross_incurred_loss_ratio
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio
GROUP BY underwriting_year
ORDER BY underwriting_year
