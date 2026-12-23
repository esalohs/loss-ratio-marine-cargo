-- dim_client (published): client dimension at the local party grain (Gate 1:
-- client_grain = local_party). Design: docs/design/pipeline_design.md.

CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :published_schema || '.dim_client')
COMMENT "Client dimension: one row per local client party (client_party_id), with its name, global party id (reference only) and broker office flag. Grain: client_party_id."
AS
SELECT
  party_id AS client_party_id,
  party_name AS client_name,
  global_party_id,
  is_broker_office
FROM IDENTIFIER(:catalog || '.' || :transform_schema || '.t_client');
