-- Report R4 (Finance and Reconciliation Analyst), turn 08
-- Question: Which underwriting year has the most claims in GBP, and how many?
SELECT underwriting_year, COUNT(DISTINCT claim_id) AS gbp_claims
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss
WHERE currency_code = 'GBP'
GROUP BY underwriting_year
ORDER BY gbp_claims DESC, underwriting_year
LIMIT 1
