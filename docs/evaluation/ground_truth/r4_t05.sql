-- r4_t05: Which 5 clients have the highest incurred losses in USD?
SELECT client_party_id, sum(incurred_usd) AS incurred_usd
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
GROUP BY client_party_id
ORDER BY incurred_usd DESC
LIMIT 5
