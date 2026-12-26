-- r2_t06: List the top 5 claims by incurred amount in USD.
SELECT claim_id, sum(incurred_usd) AS incurred_usd
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
GROUP BY claim_id
ORDER BY incurred_usd DESC
LIMIT 5
