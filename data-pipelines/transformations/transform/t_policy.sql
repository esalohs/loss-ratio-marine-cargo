-- t_policy: one row per PAS policy (policy_id).
-- Earned premium [D: earned_premium_basis, voyage_and_declaration_data]: pro rata
-- by day from inception to the valuation date, capped at expiry.
-- Underwriting year [D: underwriting_year_basis] = year(inception).
-- Class of business [D: class_of_business_rows]: CARGO INTERNATIONAL -> cargo.
-- Gross premium at 100% share; no reinsurance or brokerage deduction.
-- A rule passes only when its condition is true (null counts as a failure).

-- Staged rows before any rule (also feeds t_policy_quarantine).
CREATE TEMPORARY VIEW t_policy_staged
AS
SELECT
  s.*,
  CAST(s.written_premium_usd * s.earned_fraction AS DECIMAL(38, 6)) AS earned_premium_usd
FROM (
  SELECT
    p.policy_id,
    p.policy_number,
    cp.claim_policy_id,
    year(p.inception) AS underwriting_year,
    p.inception,
    p.expiration,
    CASE WHEN upper(trim(p.risk_covered)) = 'CARGO INTERNATIONAL' THEN 'cargo'
         ELSE lower(trim(p.risk_covered)) END AS class_of_business,
    p.currency_code,
    p.gross_premium,
    fx.rate_to_usd,
    CAST(p.gross_premium * fx.rate_to_usd AS DECIMAL(38, 6)) AS written_premium_usd,
    least(1D, greatest(0D,
      (datediff(least(v.valuation_date, p.expiration), p.inception) + 1)
      / (datediff(p.expiration, p.inception) + 1))) AS earned_fraction,
    v.valuation_date
  FROM ${source_catalog}.${source_raw_schema}.pas_policy p
  LEFT JOIN ${source_catalog}.${source_published_schema}.claim_policy cp
    ON cp.pas_policy_id = p.policy_id
  LEFT JOIN t_fx_rate fx
    ON fx.currency_code = p.currency_code
  CROSS JOIN valuation_date_v v
) s;

-- Rules of the design (exclusion_rules: invalid policy period, no FX rate).
CREATE TEMPORARY VIEW t_policy_checked (
  CONSTRAINT policy_id_present EXPECT (policy_id IS NOT NULL) ON VIOLATION FAIL UPDATE,
  CONSTRAINT valuation_date_present EXPECT (valuation_date IS NOT NULL) ON VIOLATION FAIL UPDATE,
  CONSTRAINT policy_period_valid EXPECT (coalesce(inception IS NOT NULL AND expiration >= inception, false)) ON VIOLATION DROP ROW,
  CONSTRAINT policy_currency_present EXPECT (currency_code IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT policy_fx_rate_found EXPECT (rate_to_usd IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT policy_claim_link_present EXPECT (claim_policy_id IS NOT NULL),
  CONSTRAINT earned_premium_positive EXPECT (coalesce(earned_premium_usd > 0, false))
)
AS
SELECT * FROM t_policy_staged;

CREATE OR REFRESH MATERIALIZED VIEW t_policy
COMMENT "One row per PAS policy with written and earned premium in USD, earned pro rata by day to the claims valuation date."
AS
SELECT
  policy_id,
  policy_number,
  claim_policy_id,
  underwriting_year,
  inception,
  expiration,
  class_of_business,
  currency_code,
  gross_premium,
  written_premium_usd,
  earned_fraction,
  earned_premium_usd,
  valuation_date
FROM t_policy_checked;

-- Rows a drop rule rejects, one row per (policy, failed rule).
CREATE OR REFRESH MATERIALIZED VIEW t_policy_quarantine
COMMENT "Policies removed by a drop expectation of t_policy, with the failed rule name."
AS
SELECT s.*, r.failed_rule
FROM t_policy_staged s
LATERAL VIEW explode(filter(array(
  IF(NOT coalesce(s.inception IS NOT NULL AND s.expiration >= s.inception, false), 'policy_period_valid', NULL),
  IF(s.currency_code IS NULL, 'policy_currency_present', NULL),
  IF(s.rate_to_usd IS NULL, 'policy_fx_rate_found', NULL)
), x -> x IS NOT NULL)) r AS failed_rule;
