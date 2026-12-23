-- Report R4 (Finance and Reconciliation Analyst), turn 01
-- Question: For underwriting year 2024, what are incurred claims in native currency, by currency?
SELECT currency_code, SUM(incurred) AS incurred_native
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss_by_client_year_currency
WHERE underwriting_year = 2024
GROUP BY currency_code
ORDER BY currency_code
