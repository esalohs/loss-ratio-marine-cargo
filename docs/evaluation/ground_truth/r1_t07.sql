-- Report R1 (Portfolio Underwriting Manager), turn 07
-- Question: How many distinct claims are there per underwriting year?
SELECT underwriting_year, COUNT(DISTINCT claim_id) AS claim_count
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.claim_loss
GROUP BY underwriting_year
ORDER BY underwriting_year
