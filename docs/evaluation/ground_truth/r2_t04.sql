-- r2_t04: What is the total paid loss amount in USD?
SELECT sum(paid_usd) AS paid_usd
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
