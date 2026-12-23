-- Report R2 (Claims Manager), turn 06
-- Question: How many claims have a non-zero general average amount?
SELECT COUNT(DISTINCT claim_id) AS ga_claims_nonzero
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss
WHERE is_general_average AND incurred_gross_usd <> 0
