-- Report R3 (Client Account Executive), turn 05
-- Question: How many clients are broker offices?
SELECT COUNT(*) AS broker_office_clients
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.dim_client
WHERE is_broker_office
