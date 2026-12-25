-- t_fx_rate: one fixed USD rate per currency [D: fx_rate_type,
-- precedent_seed_cargo_demo_currency_conversion]: rate type ECLIPSE, latest
-- effective_date on or before the valuation date.
CREATE OR REFRESH MATERIALIZED VIEW t_fx_rate (
  CONSTRAINT fx_rate_positive EXPECT (coalesce(rate_to_usd > 0, false)) ON VIOLATION FAIL UPDATE
)
COMMENT "One USD conversion rate per currency: rate type ECLIPSE, latest effective_date on or before the claims valuation date."
AS
SELECT
  fx.currency_code,
  fx.rate_to_usd,
  fx.rate_type,
  fx.effective_date
FROM ${source_catalog}.${source_raw_schema}.fx_rates fx
CROSS JOIN valuation_date_v v
WHERE fx.rate_type = 'ECLIPSE'
  AND fx.effective_date <= v.valuation_date
QUALIFY row_number() OVER (PARTITION BY fx.currency_code ORDER BY fx.effective_date DESC) = 1;

-- fx_one_rate_per_currency (count expectation): the source must hold exactly one
-- ECLIPSE rate per currency on the chosen effective_date, so the QUALIFY above
-- never picks one of several tied rates.
CREATE OR REFRESH PRIVATE MATERIALIZED VIEW t_fx_rate_check (
  CONSTRAINT fx_one_rate_per_currency EXPECT (rates_on_chosen_date = 1) ON VIOLATION FAIL UPDATE
)
COMMENT "Count check of t_fx_rate: source rates per currency on the chosen ECLIPSE effective_date."
AS
SELECT
  t.currency_code,
  count(*) AS rates_on_chosen_date
FROM t_fx_rate t
JOIN ${source_catalog}.${source_raw_schema}.fx_rates fx
  ON fx.currency_code = t.currency_code
 AND fx.rate_type = t.rate_type
 AND fx.effective_date = t.effective_date
GROUP BY t.currency_code;
