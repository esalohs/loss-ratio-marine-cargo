-- r2_t05: How many claims are there per underwriting year?
SELECT underwriting_year, count(DISTINCT claim_id) AS claim_count
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
GROUP BY underwriting_year
ORDER BY underwriting_year
