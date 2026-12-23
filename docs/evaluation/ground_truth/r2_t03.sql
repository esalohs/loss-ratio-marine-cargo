-- Report R2 (Claims Manager), turn 03
-- Question: Split gross incurred loss in USD by interest (cargo, expenses, general average).
SELECT interest, SUM(incurred_gross_usd) AS incurred_gross_usd
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss
GROUP BY interest
ORDER BY interest
