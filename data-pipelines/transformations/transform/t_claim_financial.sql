-- t_claim_financial: one row per financial position (loss_claims_financial_detail_id).
-- Incurred = paid + outstanding - recoveries; source paid_total and
-- outstanding_total already hold the expense components, so ACE is a memo column
-- only [D: ace_treatment]. Recoveries published as recorded [D: recoveries_display].
-- No IBNR [D: precedent_seed_cargo_demo_ibnr_excluded]. USD at the one fixed
-- rate of t_fx_rate [D: fx_rate_type].
-- A rule passes only when its condition is true (null counts as a failure).

CREATE TEMPORARY VIEW t_claim_financial_staged
AS
SELECT
  f.loss_claims_financial_detail_id,
  f.claim_id,
  c.policy_id,
  c.underwriting_year,
  c.client_party_id,
  f.currency_code,
  f.paid_total AS paid,
  f.outstanding_total AS outstanding,
  f.recovered_total AS recoveries,
  f.incurred_expense AS ace_incurred,
  f.incurred_total - f.recovered_total AS incurred,
  CAST(f.paid_total * fx.rate_to_usd AS DECIMAL(38, 6)) AS paid_usd,
  CAST(f.outstanding_total * fx.rate_to_usd AS DECIMAL(38, 6)) AS outstanding_usd,
  CAST(f.recovered_total * fx.rate_to_usd AS DECIMAL(38, 6)) AS recoveries_usd,
  CAST(f.incurred_expense * fx.rate_to_usd AS DECIMAL(38, 6)) AS ace_incurred_usd,
  CAST((f.incurred_total - f.recovered_total) * fx.rate_to_usd AS DECIMAL(38, 6)) AS incurred_usd,
  f.valued_as_of,
  c.claim_id IS NOT NULL AS claim_matched,
  f.is_current,
  f.is_inconsistent,
  f.paid_total,
  f.outstanding_total,
  f.incurred_total,
  fx.rate_to_usd,
  v.valuation_date
FROM ${source_catalog}.${source_published_schema}.loss_claims_financial_detail f
LEFT JOIN t_claim c
  ON c.claim_id = f.claim_id
LEFT JOIN t_fx_rate fx
  ON fx.currency_code = f.currency_code
CROSS JOIN valuation_date_v v;

-- Rules of the design (exclusion_rules: inconsistent financial rows,
-- non-current participations, missing currency, no FX rate).
CREATE TEMPORARY VIEW t_claim_financial_checked (
  CONSTRAINT financial_claim_matched EXPECT (claim_matched) ON VIOLATION DROP ROW,
  CONSTRAINT financial_is_current EXPECT (coalesce(is_current, false)) ON VIOLATION DROP ROW,
  CONSTRAINT financial_consistent EXPECT (coalesce(NOT is_inconsistent, false)) ON VIOLATION DROP ROW,
  CONSTRAINT financial_currency_present EXPECT (coalesce(currency_code IS NOT NULL AND trim(currency_code) <> '', false)) ON VIOLATION DROP ROW,
  CONSTRAINT financial_fx_rate_found EXPECT (rate_to_usd IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT financial_incurred_identity EXPECT (coalesce(abs(incurred_total - (paid_total + outstanding_total)) <= 0.005, false)),
  CONSTRAINT financial_amounts_non_negative EXPECT (coalesce(paid_total >= 0 AND outstanding_total >= 0, false)),
  CONSTRAINT financial_valued_at_valuation_date EXPECT (coalesce(valued_as_of = valuation_date, false))
)
AS
SELECT * FROM t_claim_financial_staged;

CREATE OR REFRESH MATERIALIZED VIEW t_claim_financial
COMMENT "One row per current claim financial position: native and USD paid, outstanding, recoveries, ACE (memo) and incurred."
AS
SELECT
  loss_claims_financial_detail_id,
  claim_id,
  policy_id,
  underwriting_year,
  client_party_id,
  currency_code,
  paid,
  outstanding,
  recoveries,
  ace_incurred,
  incurred,
  paid_usd,
  outstanding_usd,
  recoveries_usd,
  ace_incurred_usd,
  incurred_usd,
  valued_as_of
FROM t_claim_financial_checked;

CREATE OR REFRESH MATERIALIZED VIEW t_claim_financial_quarantine
COMMENT "Claim financial rows removed by a drop expectation of t_claim_financial, with the failed rule name."
AS
SELECT s.*, r.failed_rule
FROM t_claim_financial_staged s
LATERAL VIEW explode(filter(array(
  IF(NOT s.claim_matched, 'financial_claim_matched', NULL),
  IF(NOT coalesce(s.is_current, false), 'financial_is_current', NULL),
  IF(NOT coalesce(NOT s.is_inconsistent, false), 'financial_consistent', NULL),
  IF(NOT coalesce(s.currency_code IS NOT NULL AND trim(s.currency_code) <> '', false), 'financial_currency_present', NULL),
  IF(s.rate_to_usd IS NULL, 'financial_fx_rate_found', NULL)
), x -> x IS NOT NULL)) r AS failed_rule;
