-- r4_t04: How many distinct clients have claims?
SELECT count(DISTINCT client_party_id) AS clients_with_claims
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
