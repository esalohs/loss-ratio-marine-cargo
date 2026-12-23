-- t_client (transform): client parties at the local party_id grain.
-- Design: docs/design/pipeline_design.md, t_client.
-- Gate 1: client_grain = local_party; global_party_id is carried for reference
-- only and never used as a join key (join_failed_*_client_party_global = accept).

-- The fail rule party_key_unique sits on the candidate view so a duplicate
-- party_id stops the update before t_client is written.
CREATE TEMPORARY VIEW t_client_candidates (
  CONSTRAINT party_key_unique EXPECT (party_key_count = 1) ON VIOLATION FAIL UPDATE
)
COMMENT "client_party rows before t_client."
AS
SELECT
  party_id,
  trim(party_name) AS party_name,
  global_party_id,
  is_broker_office,
  count(*) OVER (PARTITION BY party_id) AS party_key_count
FROM IDENTIFIER(:source_catalog || '.raw.client_party');

CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :transform_schema || '.t_client')
COMMENT "Client parties (insured parties and broker offices). Grain: party_id."
AS
SELECT party_id, party_name, global_party_id, is_broker_office
FROM t_client_candidates;

-- t_client has no drop expectation, so its quarantine stays empty; it exists
-- so every transform table has the same quarantine contract.
CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :transform_schema || '.t_client_quarantine')
COMMENT "Client parties dropped from t_client (none: t_client has no drop expectation), with _failed_expectations and _ingested_at."
AS
SELECT *
FROM (
  SELECT
    * EXCEPT (party_key_count),
    CAST(array() AS ARRAY<STRING>) AS _failed_expectations,
    current_timestamp() AS _ingested_at
  FROM t_client_candidates
)
WHERE size(_failed_expectations) > 0;
