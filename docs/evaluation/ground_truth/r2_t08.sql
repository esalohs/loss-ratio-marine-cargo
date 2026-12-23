-- Report R2 (Claims Manager), turn 08
-- Question: List the top 5 claims by gross incurred loss in USD.
SELECT claim_id, SUM(incurred_gross_usd) AS incurred_gross_usd
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss
GROUP BY claim_id
ORDER BY incurred_gross_usd DESC
LIMIT 5
