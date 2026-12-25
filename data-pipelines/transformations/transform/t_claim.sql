-- t_claim: one row per claim (claim_id).
-- Claims attach to policies only through claim_policy_id -> pas_policy_id
-- (t_policy.claim_policy_id comes from claim_policy). Clients are keyed on
-- party_id; the global id is never joined [D: global_party_id_fan_out].
-- Underwriting year comes from the policy, not the loss date
-- [D: underwriting_year_basis]. Loss dates outside the policy period are kept
-- and flagged [D: loss_date_outside_period].
-- A rule passes only when its condition is true (null counts as a failure).

CREATE TEMPORARY VIEW t_claim_staged
AS
SELECT
  c.claim_id,
  c.claim_policy_id,
  p.policy_id,
  p.underwriting_year,
  p.class_of_business,
  c.client_party_id,
  c.claim_status_code,
  c.accident_date,
  c.close_date,
  coalesce(c.accident_date BETWEEN p.inception AND p.expiration, false) AS loss_date_in_period,
  c.is_inconsistent,
  cl.party_id,
  cl.is_broker_office,
  p.inception,
  p.expiration
FROM ${source_catalog}.${source_published_schema}.loss_claims c
LEFT JOIN t_policy p
  ON p.claim_policy_id = c.claim_policy_id
LEFT JOIN ${source_catalog}.${source_raw_schema}.client_party cl
  ON cl.party_id = c.client_party_id;

-- Rules of the design (exclusion_rules: claims with no matching policy,
-- inconsistent claims; broker-office clients flagged only).
CREATE TEMPORARY VIEW t_claim_checked (
  CONSTRAINT claim_policy_matched EXPECT (policy_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT claim_consistent EXPECT (coalesce(NOT is_inconsistent, false)) ON VIOLATION DROP ROW,
  CONSTRAINT claim_loss_date_in_period EXPECT (loss_date_in_period),
  CONSTRAINT claim_client_not_broker_office EXPECT (NOT coalesce(is_broker_office, false)),
  CONSTRAINT claim_client_found EXPECT (party_id IS NOT NULL)
)
AS
SELECT * FROM t_claim_staged;

CREATE OR REFRESH MATERIALIZED VIEW t_claim
COMMENT "One row per claim attached to its PAS policy; underwriting year from the policy; client keyed on party_id."
AS
SELECT
  claim_id,
  claim_policy_id,
  policy_id,
  underwriting_year,
  class_of_business,
  client_party_id,
  claim_status_code,
  accident_date,
  close_date,
  loss_date_in_period
FROM t_claim_checked;

CREATE OR REFRESH MATERIALIZED VIEW t_claim_quarantine
COMMENT "Claims removed by a drop expectation of t_claim, with the failed rule name."
AS
SELECT s.*, r.failed_rule
FROM t_claim_staged s
LATERAL VIEW explode(filter(array(
  IF(s.policy_id IS NULL, 'claim_policy_matched', NULL),
  IF(NOT coalesce(NOT s.is_inconsistent, false), 'claim_consistent', NULL)
), x -> x IS NOT NULL)) r AS failed_rule;
