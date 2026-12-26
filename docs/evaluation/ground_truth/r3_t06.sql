-- r3_t06: Show outstanding reserves in USD by currency.
SELECT currency_code, sum(outstanding_usd) AS outstanding_usd
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
GROUP BY currency_code
ORDER BY currency_code
