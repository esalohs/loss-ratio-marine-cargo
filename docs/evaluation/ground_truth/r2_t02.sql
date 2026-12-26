-- r2_t02: Break the claim count down by claim status.
SELECT claim_status_code, count(DISTINCT claim_id) AS claim_count
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
GROUP BY claim_status_code
ORDER BY claim_status_code
