-- r1_t03: Which underwriting year had the highest loss ratio, and what was it?
SELECT underwriting_year, sum(incurred_usd) / nullif(sum(earned_premium_usd), 0) AS gross_incurred_loss_ratio
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio
GROUP BY underwriting_year
ORDER BY gross_incurred_loss_ratio DESC
LIMIT 1
