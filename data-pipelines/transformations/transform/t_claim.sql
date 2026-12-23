-- t_claim (transform): one row per claim, matched to its PAS policy and its
-- insured client party. Design: docs/design/pipeline_design.md, t_claim.
--
-- Joins (Gate 1: client_grain = local_party; the global_party_id joins are not
-- used): loss_claims.claim_policy_id = claim_policy.claim_policy_id,
-- claim_policy.pas_policy_id = pas_policy.policy_id,
-- loss_claims.client_party_id = client_party.party_id.
-- underwriting_year = year(pas_policy.inception) (Gate 1:
-- underwriting_year_definition = policy_inception_year).
-- conveyance = 'unknown' (Gate 1: conveyance_source = proceed_without).

-- Candidate rows. The fail rule claim_key_unique sits here so a fan-out from
-- the joins stops the update before t_claim is written.
CREATE TEMPORARY VIEW t_claim_candidates (
  CONSTRAINT claim_key_unique EXPECT (claim_key_count = 1) ON VIOLATION FAIL UPDATE
)
COMMENT "Claims joined to claim_policy, pas_policy and client_party, before the t_claim drop expectations."
AS
SELECT
  lc.claim_id,
  trim(lc.broker_claim_number) AS broker_claim_number,
  trim(lc.claim_status_code) AS claim_status_code,
  lc.accident_date,
  lc.close_date,
  cp.party_id AS client_party_id,
  lc.client_party_id AS source_client_party_id,
  lc.claim_policy_id,
  CAST(pp.policy_id AS BIGINT) AS policy_id,
  trim(pp.policy_number) AS policy_number,
  pp.inception AS policy_inception,
  pp.expiration AS policy_expiration,
  year(pp.inception) AS underwriting_year,
  'unknown' AS conveyance,
  trim(lc.claim_scope_code) AS claim_scope_code,
  count(*) OVER (PARTITION BY lc.claim_id) AS claim_key_count
FROM IDENTIFIER(:source_catalog || '.published.loss_claims') AS lc
LEFT JOIN IDENTIFIER(:source_catalog || '.published.claim_policy') AS cpol
  ON lc.claim_policy_id = cpol.claim_policy_id
LEFT JOIN IDENTIFIER(:source_catalog || '.raw.pas_policy') AS pp
  ON cpol.pas_policy_id = pp.policy_id
LEFT JOIN IDENTIFIER(:source_catalog || '.raw.client_party') AS cp
  ON lc.client_party_id = cp.party_id;

CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :transform_schema || '.t_claim') (
  CONSTRAINT claim_has_policy EXPECT (policy_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT claim_has_client EXPECT (client_party_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT accident_in_policy_period EXPECT (accident_date BETWEEN policy_inception AND policy_expiration)
)
COMMENT "One row per claim with its PAS policy, insured client party (local party_id), underwriting year (policy inception year) and conveyance ('unknown': no source). Grain: claim_id."
AS
SELECT
  claim_id,
  broker_claim_number,
  claim_status_code,
  accident_date,
  close_date,
  client_party_id,
  claim_policy_id,
  policy_id,
  policy_number,
  policy_inception,
  policy_expiration,
  underwriting_year,
  conveyance,
  claim_scope_code
FROM t_claim_candidates;

-- Rows that fail a drop expectation of t_claim, with the rules they failed.
CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :transform_schema || '.t_claim_quarantine')
COMMENT "Claims dropped from t_claim, with _failed_expectations (rule names) and _ingested_at."
AS
SELECT *
FROM (
  SELECT
    * EXCEPT (claim_key_count),
    filter(
      array(
        CASE WHEN NOT coalesce(policy_id IS NOT NULL, false) THEN 'claim_has_policy' END,
        CASE WHEN NOT coalesce(client_party_id IS NOT NULL, false) THEN 'claim_has_client' END
      ),
      x -> x IS NOT NULL
    ) AS _failed_expectations,
    current_timestamp() AS _ingested_at
  FROM t_claim_candidates
)
WHERE size(_failed_expectations) > 0;
