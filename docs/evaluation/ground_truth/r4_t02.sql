-- Report R4 (Finance and Reconciliation Analyst), turn 02
-- Question: What FX rates to USD are used for GBP and EUR claims?
SELECT currency_code, MAX(fx_rate_to_usd) AS fx_rate_to_usd
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss
WHERE currency_code IN ('GBP', 'EUR')
GROUP BY currency_code
ORDER BY currency_code
