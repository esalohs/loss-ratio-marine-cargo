-- Report R2 (Claims Manager), turn 04
-- Question: What is the gross loss ratio excluding general average?
SELECT SUM(incurred_gross_ex_ga_usd) / SUM(gross_premium_usd) AS gross_loss_ratio_ex_ga
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio
