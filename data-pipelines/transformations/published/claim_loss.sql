-- claim_loss (published): claim losses by interest section in original
-- currency and USD. Design: docs/design/pipeline_design.md, claim_loss.
--
-- Gate 1 answers implemented here:
-- * general_average_split = interest_section_of_claim: interest and
--   is_general_average come from t_claim_interest.
-- * precedent_seed_cargo_demo_currency_conversion = change and
--   original_currency_loss_ratio = usd_ratio_with_original_amounts: original
--   currency amounts are kept next to USD amounts.
-- * fx_rate_type = eclipse, fx_rate_date = valuation_date_as_of: one rate per
--   currency, the latest of type fx_rate_type on or before valuation_date
--   (temporary view fx_rate_as_of in transform/t_fx_rate.sql).
-- * net_of_recoveries = gross_minus_recoveries: incurred_net = incurred_gross -
--   recoveries. Recoveries come from t_claim_financials.recovered_total per
--   claim x currency and are spread over the claim's interest rows in
--   proportion to incurred (equally when incurred is 0). They are 0 today.
-- * precedent seed_cargo_demo/ibnr_excluded: incurred is reported only (paid +
--   outstanding); no IBNR is added.

-- A pipeline dataset read through IDENTIFIER() resolves only in a top-level
-- FROM, not inside a CTE, so each read below is a temporary view.
CREATE TEMPORARY VIEW claim_loss_recoveries
COMMENT "t_claim_financials recovered_total per claim x currency."
AS
SELECT claim_id, currency_code, sum(recovered_total) AS recovered
FROM IDENTIFIER(:catalog || '.' || :transform_schema || '.t_claim_financials')
GROUP BY claim_id, currency_code;

CREATE TEMPORARY VIEW claim_loss_interest
COMMENT "t_claim_interest rows with the claim x currency incurred total and row count (for spreading recoveries)."
AS
SELECT
  *,
  sum(incurred) OVER (PARTITION BY claim_id, currency_code) AS claim_currency_incurred,
  count(*) OVER (PARTITION BY claim_id, currency_code) AS claim_currency_rows
FROM IDENTIFIER(:catalog || '.' || :transform_schema || '.t_claim_interest');

CREATE TEMPORARY VIEW claim_loss_base
COMMENT "Interest rows with claim attributes and spread recoveries, in original currency."
AS
SELECT
    i.claim_id,
    i.currency_code,
    i.interest,
    i.is_general_average,
    tc.underwriting_year,
    tc.client_party_id,
    tc.conveyance,
    tc.claim_status_code,
    tc.policy_id,
    CAST(i.paid AS DECIMAL(19, 4)) AS paid,
    CAST(i.outstanding AS DECIMAL(19, 4)) AS outstanding,
    CAST(i.incurred AS DECIMAL(19, 4)) AS incurred_gross,
    CAST(
      coalesce(r.recovered, 0)
      * CASE
          WHEN i.claim_currency_incurred <> 0 THEN i.incurred / i.claim_currency_incurred
          ELSE 1.0 / i.claim_currency_rows
        END
      AS DECIMAL(19, 4)
    ) AS recoveries
  FROM IDENTIFIER(:catalog || '.' || :transform_schema || '.t_claim') AS tc
  INNER JOIN claim_loss_interest AS i
    ON i.claim_id = tc.claim_id
  LEFT JOIN claim_loss_recoveries AS r
    ON i.claim_id = r.claim_id AND i.currency_code = r.currency_code;

CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :published_schema || '.claim_loss')
COMMENT "Claim losses by interest section: paid, outstanding, incurred gross, recoveries and incurred net in original currency and in USD (ECLIPSE rate as of the valuation date). Grain: claim_id x currency_code x interest."
AS
SELECT
  b.claim_id,
  b.currency_code,
  b.interest,
  b.is_general_average,
  b.underwriting_year,
  b.client_party_id,
  b.conveyance,
  b.claim_status_code,
  b.policy_id,
  b.paid,
  b.outstanding,
  b.incurred_gross,
  b.recoveries,
  CAST(b.incurred_gross - b.recoveries AS DECIMAL(19, 4)) AS incurred_net,
  CAST(b.paid * fx.fx_rate_to_usd AS DECIMAL(19, 4)) AS paid_usd,
  CAST(b.outstanding * fx.fx_rate_to_usd AS DECIMAL(19, 4)) AS outstanding_usd,
  CAST(b.incurred_gross * fx.fx_rate_to_usd AS DECIMAL(19, 4)) AS incurred_gross_usd,
  CAST(b.recoveries * fx.fx_rate_to_usd AS DECIMAL(19, 4)) AS recoveries_usd,
  CAST((b.incurred_gross - b.recoveries) * fx.fx_rate_to_usd AS DECIMAL(19, 4)) AS incurred_net_usd,
  fx.fx_rate_type,
  fx.fx_rate_date,
  fx.fx_rate_to_usd,
  CAST(:valuation_date AS DATE) AS valuation_date
FROM claim_loss_base AS b
LEFT JOIN fx_rate_as_of AS fx
  ON b.currency_code = fx.currency_code;
