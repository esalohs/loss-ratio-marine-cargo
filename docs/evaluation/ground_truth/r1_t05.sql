-- r1_t05: For underwriting year 2026, compare the written premium with the earned premium.
SELECT sum(written_premium_usd) AS written_premium_usd, sum(earned_premium_usd) AS earned_premium_usd
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio
WHERE underwriting_year = 2026
