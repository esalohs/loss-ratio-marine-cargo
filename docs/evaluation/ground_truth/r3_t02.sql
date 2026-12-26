-- r3_t02: How many claims are there in each currency?
SELECT currency_code, count(DISTINCT claim_id) AS claim_count
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
GROUP BY currency_code
ORDER BY currency_code
