-- policy_loss_ratio: one row per policy (policy_id), including policies with no
-- claims (premium side drives the join). Cargo rows only [D: class_of_business_rows].
-- Immature years [D: immature_years] = the latest two underwriting years at the
-- valuation date. claim_count counts all claims, including zero-incurred ones
-- [D: claim_count_basis]. loss_ratio is null when earned premium <= 0.
CREATE OR REFRESH MATERIALIZED VIEW ${published_catalog}.${published_schema}.policy_loss_ratio
COMMENT "Gross incurred loss ratio per marine cargo policy (USD, earned premium to the claims valuation date). The source holds no hull and machinery or marine liability business; only marine cargo rows are published."
AS
SELECT
  p.policy_id,
  p.policy_number,
  p.underwriting_year,
  p.class_of_business,
  p.inception,
  p.expiration,
  p.underwriting_year >= year(p.valuation_date) - 1 AS is_immature,
  p.valuation_date,
  p.written_premium_usd,
  p.earned_premium_usd,
  coalesce(f.paid_usd, 0) AS paid_usd,
  coalesce(f.outstanding_usd, 0) AS outstanding_usd,
  coalesce(f.recoveries_usd, 0) AS recoveries_usd,
  coalesce(f.ace_incurred_usd, 0) AS ace_incurred_usd,
  coalesce(f.incurred_usd, 0) AS incurred_usd,
  coalesce(c.claim_count, 0) AS claim_count,
  CASE WHEN p.earned_premium_usd > 0
       THEN coalesce(f.incurred_usd, 0) / p.earned_premium_usd END AS loss_ratio
FROM t_policy p
LEFT JOIN (
  SELECT
    policy_id,
    sum(paid_usd) AS paid_usd,
    sum(outstanding_usd) AS outstanding_usd,
    sum(recoveries_usd) AS recoveries_usd,
    sum(ace_incurred_usd) AS ace_incurred_usd,
    sum(incurred_usd) AS incurred_usd
  FROM t_claim_financial
  GROUP BY policy_id
) f ON f.policy_id = p.policy_id
LEFT JOIN (
  SELECT policy_id, count(DISTINCT claim_id) AS claim_count
  FROM t_claim
  GROUP BY policy_id
) c ON c.policy_id = p.policy_id
WHERE p.class_of_business = 'cargo';
