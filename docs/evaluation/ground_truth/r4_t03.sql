-- r4_t03: Which policy has the highest loss ratio, and what is that loss ratio?
SELECT policy_number, incurred_usd / earned_premium_usd AS loss_ratio
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio
WHERE earned_premium_usd > 0
ORDER BY loss_ratio DESC
LIMIT 1
