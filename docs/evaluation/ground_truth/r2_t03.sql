-- r2_t03: What is the total outstanding reserve in USD?
SELECT sum(outstanding_usd) AS outstanding_usd
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
