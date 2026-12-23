-- Report R2 (Claims Manager), turn 02
-- Question: What is the total outstanding reserve in USD?
SELECT SUM(outstanding_usd) AS total_outstanding_usd
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss
