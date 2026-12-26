-- r3_t08: Which currency had the highest incurred losses in USD for underwriting year 2024?
SELECT currency_code, sum(incurred_usd) AS incurred_usd
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
WHERE underwriting_year = 2024
GROUP BY currency_code
ORDER BY incurred_usd DESC
LIMIT 1
