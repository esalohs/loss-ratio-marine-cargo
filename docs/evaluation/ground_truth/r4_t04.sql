-- Report R4 (Finance and Reconciliation Analyst), turn 04
-- Question: What are total recoveries in USD?
SELECT SUM(recoveries_usd) AS total_recoveries_usd
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss
