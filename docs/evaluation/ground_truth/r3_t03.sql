-- r3_t03: What is the total incurred amount for GBP claims, in original currency and in USD?
SELECT sum(incurred) AS incurred_original_currency, sum(incurred_usd) AS incurred_usd
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
WHERE currency_code = 'GBP'
