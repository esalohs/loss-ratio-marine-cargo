-- Report R2 (Claims Manager), turn 05
-- Question: What is the total general average incurred loss in USD?
SELECT SUM(incurred_gross_usd) AS ga_incurred_gross_usd
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss
WHERE is_general_average
