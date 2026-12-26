-- r4_t02: List the top 5 policies by incurred losses in USD, with their policy numbers.
SELECT policy_number, incurred_usd
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio
ORDER BY incurred_usd DESC
LIMIT 5
