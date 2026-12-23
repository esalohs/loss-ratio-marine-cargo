-- Report R3 (Client Account Executive), turn 01
-- Question: How many clients have at least one policy?
SELECT COUNT(DISTINCT client_party_id) AS clients_with_policies
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.dim_policy
