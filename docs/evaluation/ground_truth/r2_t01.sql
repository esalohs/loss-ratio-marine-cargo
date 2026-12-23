-- Report R2 (Claims Manager), turn 01
-- Question: How many claims are open and how many are closed?
SELECT claim_status_code, COUNT(DISTINCT claim_id) AS claim_count
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss
GROUP BY claim_status_code
ORDER BY claim_status_code
