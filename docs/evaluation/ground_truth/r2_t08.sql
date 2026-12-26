-- r2_t08: What are total recoveries in USD?
SELECT sum(recoveries_usd) AS recoveries_usd
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
