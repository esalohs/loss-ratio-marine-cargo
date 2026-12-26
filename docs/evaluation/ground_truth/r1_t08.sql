-- r1_t08: Now show the paid loss ratio by underwriting year.
SELECT underwriting_year, sum(paid_usd) / nullif(sum(earned_premium_usd), 0) AS paid_loss_ratio
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio
GROUP BY underwriting_year
ORDER BY underwriting_year
