-- Valuation date [D: valuation_date, valuation_date_rule]: the latest claims
-- valuation date of the current financial rows, not the pipeline run date.
-- Premium, claims and the control are then on one date and a rerun on the same
-- claims data gives the same ratio. One row.
CREATE TEMPORARY VIEW valuation_date_v
COMMENT "Claims valuation date: max(valued_as_of) of the current rows of loss_claims_financial_detail"
AS
SELECT max(valued_as_of) AS valuation_date
FROM ${source_catalog}.${source_published_schema}.loss_claims_financial_detail
WHERE is_current;
