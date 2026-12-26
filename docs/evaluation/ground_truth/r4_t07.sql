-- r4_t07: What are the total allocated claims expenses (ACE) in USD by underwriting year?
SELECT underwriting_year, sum(ace_incurred_usd) AS ace_incurred_usd
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.policy_loss_ratio
GROUP BY underwriting_year
ORDER BY underwriting_year
