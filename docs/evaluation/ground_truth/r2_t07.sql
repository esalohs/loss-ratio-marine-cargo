-- r2_t07: What is the average incurred loss per claim in USD?
SELECT sum(incurred_usd) / count(DISTINCT claim_id) AS avg_incurred_per_claim_usd
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
