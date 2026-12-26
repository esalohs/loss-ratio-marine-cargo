-- r4_t06: What is the average earned premium per policy for underwriting year 2024?
SELECT sum(earned_premium_usd) / count(DISTINCT policy_id) AS avg_earned_premium_per_policy_usd
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio
WHERE underwriting_year = 2024
