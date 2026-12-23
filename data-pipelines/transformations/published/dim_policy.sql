-- dim_policy (published): policy dimension with the underwriting year (Gate 1:
-- underwriting_year_definition = policy_inception_year). Design:
-- docs/design/pipeline_design.md.

CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :published_schema || '.dim_policy')
COMMENT "Policy dimension: one row per PAS policy with policy number, inception, expiration, underwriting year (inception year), premium currency, HERETO share and attributed client party. Grain: policy_id."
AS
SELECT
  policy_id,
  policy_number,
  inception,
  expiration,
  underwriting_year,
  currency_code,
  hereto_share_pct,
  gross_premium,
  client_party_id,
  client_attribution
FROM IDENTIFIER(:catalog || '.' || :transform_schema || '.t_policy');
