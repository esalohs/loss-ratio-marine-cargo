-- t_policy (transform): one row per PAS policy with its written gross premium
-- and its client. Design: docs/design/pipeline_design.md, t_policy.
--
-- Gate 1: precedent_seed_cargo_demo_earned_premium_denominator = change (the
-- loss ratio denominator is written gross premium from pas_policy);
-- earned_premium_source = not_available; underwriting_year =
-- year(inception); premium_client_attribution = claim_client_then_insured_name:
-- the single client of the policy's claims, else the one non-broker party
-- whose party_name equals pas_policy.insured_name.

-- Clients of each policy's claims. A pipeline dataset read through
-- IDENTIFIER() resolves only in a top-level FROM, not inside a CTE, so this
-- read is its own temporary view.
CREATE TEMPORARY VIEW t_policy_claim_client
COMMENT "Per policy in t_claim: the smallest client party id and the number of distinct client parties of its claims."
AS
SELECT
  policy_id,
  min(client_party_id) AS client_party_id,
  count(DISTINCT client_party_id) AS client_count
FROM IDENTIFIER(:catalog || '.' || :transform_schema || '.t_claim')
GROUP BY policy_id;

CREATE TEMPORARY VIEW t_policy_candidates
COMMENT "pas_policy rows with their attributed client party, before the t_policy drop expectations."
AS
WITH name_client AS (
  SELECT
    party_name,
    min(party_id) AS party_id,
    count(*) AS party_count
  FROM IDENTIFIER(:source_catalog || '.raw.client_party')
  WHERE NOT is_broker_office
  GROUP BY ALL
)
SELECT
  CAST(pp.policy_id AS BIGINT) AS policy_id,
  trim(pp.policy_number) AS policy_number,
  pp.inception,
  pp.expiration,
  year(pp.inception) AS underwriting_year,
  pp.gross_premium,
  trim(pp.currency_code) AS currency_code,
  pp.hereto_share_pct,
  trim(pp.insured_name) AS insured_name,
  CASE
    WHEN cc.client_count = 1 THEN cc.client_party_id
    WHEN nc.party_count = 1 THEN nc.party_id
  END AS client_party_id,
  CASE
    WHEN cc.client_count = 1 THEN 'claim_client'
    WHEN nc.party_count = 1 THEN 'insured_name'
  END AS client_attribution
FROM IDENTIFIER(:source_catalog || '.raw.pas_policy') AS pp
LEFT JOIN t_policy_claim_client AS cc
  ON CAST(pp.policy_id AS BIGINT) = cc.policy_id
LEFT JOIN name_client AS nc
  ON trim(pp.insured_name) = trim(nc.party_name);

CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :transform_schema || '.t_policy') (
  CONSTRAINT premium_positive EXPECT (gross_premium > 0) ON VIOLATION DROP ROW,
  CONSTRAINT inception_present EXPECT (inception IS NOT NULL AND expiration >= inception) ON VIOLATION DROP ROW,
  CONSTRAINT premium_currency_usd EXPECT (currency_code = 'USD'),
  CONSTRAINT policy_has_client EXPECT (client_party_id IS NOT NULL)
)
COMMENT "One row per PAS policy: written gross premium (native currency), underwriting year (inception year), HERETO share and attributed client party (claim client, else insured name). Grain: policy_id."
AS
SELECT
  policy_id,
  policy_number,
  inception,
  expiration,
  underwriting_year,
  gross_premium,
  currency_code,
  hereto_share_pct,
  client_party_id,
  client_attribution
FROM t_policy_candidates;

CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :transform_schema || '.t_policy_quarantine')
COMMENT "Policies dropped from t_policy, with _failed_expectations (rule names) and _ingested_at."
AS
SELECT *
FROM (
  SELECT
    *,
    filter(
      array(
        CASE WHEN NOT coalesce(gross_premium > 0, false) THEN 'premium_positive' END,
        CASE WHEN NOT coalesce(inception IS NOT NULL AND expiration >= inception, false) THEN 'inception_present' END
      ),
      x -> x IS NOT NULL
    ) AS _failed_expectations,
    current_timestamp() AS _ingested_at
  FROM t_policy_candidates
)
WHERE size(_failed_expectations) > 0;
