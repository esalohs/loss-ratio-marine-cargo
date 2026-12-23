-- Report R2 (Claims Manager), turn 07
-- Question: Show gross incurred loss by claim currency, in the original currency.
SELECT currency_code, SUM(incurred_gross) AS incurred_gross_original
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss
GROUP BY currency_code
ORDER BY currency_code
