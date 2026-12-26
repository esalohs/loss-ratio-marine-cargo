-- r3_t01: Show incurred losses in USD by original claim currency.
SELECT currency_code, sum(incurred_usd) AS incurred_usd
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
GROUP BY currency_code
ORDER BY incurred_usd DESC
