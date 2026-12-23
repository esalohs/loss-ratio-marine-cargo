-- t_fx_rate (transform): FX rates to USD by currency, rate type and effective
-- date. Design: docs/design/pipeline_design.md, t_fx_rate.
-- Gate 1: fx_rate_type = eclipse (parameter fx_rate_type, default ECLIPSE);
-- fx_rate_date = valuation_date_as_of (the published tables take the latest
-- rate on or before the valuation date, parameter valuation_date).

CREATE TEMPORARY VIEW t_fx_rate_candidates
COMMENT "fx_rates rows before the t_fx_rate drop expectations."
AS
SELECT
  trim(currency_code) AS currency_code,
  trim(rate_type) AS rate_type,
  effective_date,
  rate_to_usd
FROM IDENTIFIER(:source_catalog || '.raw.fx_rates');

CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :transform_schema || '.t_fx_rate') (
  CONSTRAINT rate_positive EXPECT (rate_to_usd > 0) ON VIOLATION DROP ROW
)
COMMENT "FX rates: USD per one unit of currency_code. Grain: currency_code x rate_type x effective_date."
AS
SELECT currency_code, rate_type, effective_date, rate_to_usd
FROM t_fx_rate_candidates;

CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :transform_schema || '.t_fx_rate_quarantine')
COMMENT "FX rates dropped from t_fx_rate, with _failed_expectations (rule names) and _ingested_at."
AS
SELECT *
FROM (
  SELECT
    *,
    filter(
      array(
        CASE WHEN NOT coalesce(rate_to_usd > 0, false) THEN 'rate_positive' END
      ),
      x -> x IS NOT NULL
    ) AS _failed_expectations,
    current_timestamp() AS _ingested_at
  FROM t_fx_rate_candidates
)
WHERE size(_failed_expectations) > 0;

-- As-of rate per currency for the chosen rate type: the latest effective date
-- on or before the valuation date. Used by the published tables.
CREATE TEMPORARY VIEW fx_rate_as_of
COMMENT "Latest rate of type fx_rate_type on or before valuation_date, one row per currency."
AS
SELECT
  currency_code,
  rate_type AS fx_rate_type,
  effective_date AS fx_rate_date,
  rate_to_usd AS fx_rate_to_usd,
  CAST(:valuation_date AS DATE) AS valuation_date
FROM IDENTIFIER(:catalog || '.' || :transform_schema || '.t_fx_rate')
WHERE rate_type = :fx_rate_type
  AND effective_date <= CAST(:valuation_date AS DATE)
QUALIFY row_number() OVER (PARTITION BY currency_code ORDER BY effective_date DESC) = 1;

-- rate_fresh (warn): the as-of rate of each currency is at most
-- fx_max_age_days before the valuation date.
CREATE OR REFRESH PRIVATE MATERIALIZED VIEW t_fx_rate_fresh_check (
  CONSTRAINT rate_fresh EXPECT (datediff(valuation_date, fx_rate_date) <= CAST(:fx_max_age_days AS INT))
)
COMMENT "Check: age of the as-of FX rate per currency at the valuation date."
AS
SELECT currency_code, fx_rate_type, fx_rate_date, valuation_date
FROM fx_rate_as_of;
