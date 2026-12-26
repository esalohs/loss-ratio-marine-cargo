-- r3_t05: Show paid losses in USD by currency.
SELECT currency_code, sum(paid_usd) AS paid_usd
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
GROUP BY currency_code
ORDER BY paid_usd DESC
