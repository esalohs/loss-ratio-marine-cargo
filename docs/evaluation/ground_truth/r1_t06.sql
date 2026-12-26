-- r1_t06: What is the combined loss ratio across the mature underwriting years only, excluding the immature years?
SELECT sum(incurred_usd) / sum(earned_premium_usd) AS gross_incurred_loss_ratio
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio
WHERE NOT is_immature
