-- r1_t01: What is the overall gross incurred loss ratio for the marine cargo portfolio?
SELECT sum(incurred_usd) / sum(earned_premium_usd) AS gross_incurred_loss_ratio
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio
