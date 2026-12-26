-- r2_t01: How many claims do we have in total?
SELECT count(DISTINCT claim_id) AS claim_count
FROM crb_we_marine_uat.dev_ethan_lee_marine_cargo_published.claim_financials
