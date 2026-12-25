-- loss_ratio_by_year_class: class rows, a total per underwriting year and one
-- portfolio row. Totals are recomputed from sums (summed incurred / summed earned
-- premium), never averaged.
CREATE OR REFRESH MATERIALIZED VIEW ${published_catalog}.${published_schema}.loss_ratio_by_year_class
COMMENT "Gross incurred loss ratio by underwriting year and class of business, with a total per year and for the portfolio (row_type class | year_total | portfolio_total; USD). The source holds no hull and machinery or marine liability business; only marine cargo rows are published."
AS
SELECT
  CASE WHEN grouping(underwriting_year) = 1 THEN 'portfolio_total'
       WHEN grouping(class_of_business) = 1 THEN 'year_total'
       ELSE 'class' END AS row_type,
  underwriting_year,
  class_of_business,
  CASE WHEN grouping(underwriting_year) = 0 THEN bool_or(is_immature) END AS is_immature,
  max(valuation_date) AS valuation_date,
  count(*) AS policy_count,
  sum(written_premium_usd) AS written_premium_usd,
  sum(earned_premium_usd) AS earned_premium_usd,
  sum(paid_usd) AS paid_usd,
  sum(outstanding_usd) AS outstanding_usd,
  sum(recoveries_usd) AS recoveries_usd,
  sum(ace_incurred_usd) AS ace_incurred_usd,
  sum(incurred_usd) AS incurred_usd,
  sum(claim_count) AS claim_count,
  CASE WHEN sum(earned_premium_usd) > 0
       THEN sum(incurred_usd) / sum(earned_premium_usd) END AS loss_ratio
FROM ${published_catalog}.${published_schema}.policy_loss_ratio
GROUP BY ROLLUP (underwriting_year, class_of_business);
