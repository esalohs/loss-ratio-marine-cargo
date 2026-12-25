-- excluded_records: every record removed by a drop expectation (action excluded)
-- plus the warn rows the request asks to list (action flagged): loss date outside
-- the policy period, zero or negative earned premium, broker-office client
-- [D: exclusion_rules, loss_date_outside_period].
CREATE OR REFRESH MATERIALIZED VIEW ${published_catalog}.${published_schema}.excluded_records
COMMENT "Records excluded from or flagged in the loss ratio, one row per (source_table, record_id, rule), with a plain-language reason."
AS
WITH rows AS (
  SELECT 'pas_policy' AS source_table, CAST(policy_id AS STRING) AS record_id,
         CAST(policy_id AS BIGINT) AS policy_id, CAST(NULL AS BIGINT) AS claim_id,
         underwriting_year, failed_rule AS rule, 'excluded' AS action
  FROM t_policy_quarantine
  UNION ALL
  SELECT 'loss_claims', CAST(claim_id AS STRING), CAST(policy_id AS BIGINT), claim_id,
         underwriting_year, failed_rule, 'excluded'
  FROM t_claim_quarantine
  UNION ALL
  SELECT 'loss_claims_financial_detail', CAST(loss_claims_financial_detail_id AS STRING),
         CAST(policy_id AS BIGINT), claim_id, underwriting_year, failed_rule, 'excluded'
  FROM t_claim_financial_quarantine
  UNION ALL
  SELECT 'pas_policy', CAST(policy_id AS STRING), CAST(policy_id AS BIGINT), CAST(NULL AS BIGINT),
         underwriting_year, 'earned_premium_positive', 'flagged'
  FROM t_policy
  WHERE NOT coalesce(earned_premium_usd > 0, false)
  UNION ALL
  SELECT 'pas_policy', CAST(policy_id AS STRING), CAST(policy_id AS BIGINT), CAST(NULL AS BIGINT),
         underwriting_year, 'class_of_business_not_cargo', 'excluded'
  FROM t_policy
  WHERE NOT coalesce(class_of_business = 'cargo', false)
  UNION ALL
  SELECT 'loss_claims', CAST(claim_id AS STRING), CAST(policy_id AS BIGINT), claim_id,
         underwriting_year, 'claim_loss_date_in_period', 'flagged'
  FROM t_claim
  WHERE NOT loss_date_in_period
  UNION ALL
  SELECT 'loss_claims', CAST(c.claim_id AS STRING), CAST(c.policy_id AS BIGINT), c.claim_id,
         c.underwriting_year, 'claim_client_not_broker_office', 'flagged'
  FROM t_claim c
  JOIN ${source_catalog}.${source_raw_schema}.client_party cl
    ON cl.party_id = c.client_party_id
  WHERE coalesce(cl.is_broker_office, false)
)
SELECT
  source_table,
  record_id,
  policy_id,
  claim_id,
  underwriting_year,
  rule,
  action,
  CASE rule
    WHEN 'policy_period_valid' THEN 'Policy has no inception date or expires before it incepts'
    WHEN 'policy_currency_present' THEN 'Policy has no currency'
    WHEN 'policy_fx_rate_found' THEN 'No ECLIPSE USD rate for the policy currency'
    WHEN 'claim_policy_matched' THEN 'Claim does not match a valid policy'
    WHEN 'claim_consistent' THEN 'Claim is marked inconsistent in the source'
    WHEN 'financial_claim_matched' THEN 'Financial row does not match a kept claim'
    WHEN 'financial_is_current' THEN 'Financial row is not the current participation'
    WHEN 'financial_consistent' THEN 'Financial row is marked inconsistent in the source'
    WHEN 'financial_currency_present' THEN 'Financial row has no currency'
    WHEN 'financial_fx_rate_found' THEN 'No ECLIPSE USD rate for the financial row currency'
    WHEN 'earned_premium_positive' THEN 'Earned premium is zero or negative; kept, loss ratio left empty'
    WHEN 'class_of_business_not_cargo' THEN 'Policy is not marine cargo; only cargo rows are published'
    WHEN 'claim_loss_date_in_period' THEN 'Loss date is outside the policy period; kept and flagged'
    WHEN 'claim_client_not_broker_office' THEN 'Client is a broker office; kept and flagged'
  END AS reason
FROM rows;
