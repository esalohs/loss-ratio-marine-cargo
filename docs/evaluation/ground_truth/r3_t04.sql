-- r3_t04: What share of total incurred losses in USD comes from claims denominated in USD?
SELECT sum(CASE WHEN currency_code = 'USD' THEN incurred_usd ELSE 0 END) / sum(incurred_usd) AS usd_share
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
