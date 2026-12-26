-- r3_t07: For underwriting year 2021, show incurred losses in USD by currency.
SELECT currency_code, sum(incurred_usd) AS incurred_usd
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
WHERE underwriting_year = 2021
GROUP BY currency_code
ORDER BY incurred_usd DESC
