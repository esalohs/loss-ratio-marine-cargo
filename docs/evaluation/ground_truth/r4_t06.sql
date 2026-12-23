-- Report R4 (Finance and Reconciliation Analyst), turn 06
-- Question: What is the valuation date of the claims data?
SELECT MAX(valuation_date) AS valuation_date
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss
