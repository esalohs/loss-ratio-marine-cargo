-- policy_loss_ratio (published): written gross premium and claim losses per
-- policy in USD, the inputs of the loss ratio. Design:
-- docs/design/pipeline_design.md, policy_loss_ratio.
--
-- Claims are summed to the policy first, then joined to the policy premium, so
-- the premium is never repeated per claim. Ratios are not stored: the semantic
-- layer computes loss ratio = sum(incurred_*_usd) / sum(gross_premium_usd).
-- Gate 1: earned premium denominator changed to written gross premium
-- (earned_premium_source = not_available); premium_client_attribution =
-- claim_client_then_insured_name (t_policy.client_party_id);
-- original_currency_loss_ratio = usd_ratio_with_original_amounts.

-- Claim losses per policy. A pipeline dataset read through IDENTIFIER()
-- resolves only in a top-level FROM, not inside a CTE, so this is a temporary
-- view.
CREATE TEMPORARY VIEW policy_loss_ratio_claims
COMMENT "claim_loss summed to policy_id: USD losses in total, without and with general average only, and the distinct claim count."
AS
SELECT
    policy_id,
    sum(incurred_gross_usd) AS incurred_gross_usd,
    sum(incurred_net_usd) AS incurred_net_usd,
    sum(paid_usd) AS paid_usd,
    sum(CASE WHEN NOT is_general_average THEN incurred_gross_usd ELSE 0 END) AS incurred_gross_ex_ga_usd,
    sum(CASE WHEN NOT is_general_average THEN incurred_net_usd ELSE 0 END) AS incurred_net_ex_ga_usd,
    sum(CASE WHEN NOT is_general_average THEN paid_usd ELSE 0 END) AS paid_ex_ga_usd,
    sum(CASE WHEN is_general_average THEN incurred_gross_usd ELSE 0 END) AS incurred_gross_ga_usd,
    sum(CASE WHEN is_general_average THEN incurred_net_usd ELSE 0 END) AS incurred_net_ga_usd,
    sum(CASE WHEN is_general_average THEN paid_usd ELSE 0 END) AS paid_ga_usd,
    count(DISTINCT claim_id) AS claim_count
  FROM IDENTIFIER(:catalog || '.' || :published_schema || '.claim_loss')
  GROUP BY policy_id;

CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :published_schema || '.policy_loss_ratio')
COMMENT "Per policy: written gross premium and incurred gross / net, paid, general average and non general average claim losses in USD, and the claim count. Ratios are computed at query time. Grain: policy_id."
AS
SELECT
  p.policy_id,
  p.policy_number,
  p.underwriting_year,
  p.client_party_id,
  'unknown' AS conveyance,
  p.currency_code AS premium_currency_code,
  p.gross_premium,
  CAST(p.gross_premium * fx.fx_rate_to_usd AS DECIMAL(19, 4)) AS gross_premium_usd,
  coalesce(c.incurred_gross_usd, 0) AS incurred_gross_usd,
  coalesce(c.incurred_net_usd, 0) AS incurred_net_usd,
  coalesce(c.paid_usd, 0) AS paid_usd,
  coalesce(c.incurred_gross_ex_ga_usd, 0) AS incurred_gross_ex_ga_usd,
  coalesce(c.incurred_net_ex_ga_usd, 0) AS incurred_net_ex_ga_usd,
  coalesce(c.paid_ex_ga_usd, 0) AS paid_ex_ga_usd,
  coalesce(c.incurred_gross_ga_usd, 0) AS incurred_gross_ga_usd,
  coalesce(c.incurred_net_ga_usd, 0) AS incurred_net_ga_usd,
  coalesce(c.paid_ga_usd, 0) AS paid_ga_usd,
  coalesce(c.claim_count, 0) AS claim_count,
  fx.fx_rate_type,
  fx.fx_rate_date,
  CAST(:valuation_date AS DATE) AS valuation_date
FROM IDENTIFIER(:catalog || '.' || :transform_schema || '.t_policy') AS p
LEFT JOIN policy_loss_ratio_claims AS c
  ON p.policy_id = c.policy_id
LEFT JOIN fx_rate_as_of AS fx
  ON p.currency_code = fx.currency_code;
