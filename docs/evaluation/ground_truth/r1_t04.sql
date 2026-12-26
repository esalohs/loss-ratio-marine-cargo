-- r1_t04: What was the total earned premium in USD for each underwriting year?
SELECT underwriting_year, sum(earned_premium_usd) AS earned_premium_usd
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio
GROUP BY underwriting_year
ORDER BY underwriting_year
