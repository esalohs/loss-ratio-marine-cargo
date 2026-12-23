-- Report R3 (Client Account Executive), turn 02
-- Question: Who are the top 5 clients by gross incurred loss in USD? Show the client party id.
SELECT client_party_id, SUM(incurred_gross_usd) AS incurred_gross_usd
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.policy_loss_ratio
GROUP BY client_party_id
ORDER BY incurred_gross_usd DESC
LIMIT 5
