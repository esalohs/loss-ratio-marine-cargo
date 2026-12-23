-- Report R4 (Finance and Reconciliation Analyst), turn 05
-- Question: For underwriting year 2023, what are paid loss and gross incurred loss in USD?
SELECT SUM(paid_usd) AS paid_usd, SUM(incurred_gross_usd) AS incurred_gross_usd
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio
WHERE underwriting_year = 2023
