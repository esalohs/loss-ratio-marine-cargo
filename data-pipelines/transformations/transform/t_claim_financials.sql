-- t_claim_financials (transform): curated native-currency balances per claim,
-- participation and currency. Design: docs/design/pipeline_design.md,
-- t_claim_financials. Gate 1: claim_amount_source = curated_financial_detail
-- (the authoritative control reconciles to these balances).

CREATE TEMPORARY VIEW t_claim_financials_candidates
COMMENT "loss_claims_financial_detail rows matched to t_claim, before the t_claim_financials drop expectations."
AS
SELECT
  fd.loss_claims_financial_detail_id,
  tc.claim_id,
  fd.claim_id AS source_claim_id,
  fd.claim_party_role_relationship_id,
  trim(fd.currency_code) AS currency_code,
  fd.incurred_claim,
  fd.incurred_medical,
  fd.incurred_expense,
  fd.incurred_total,
  fd.paid_claim,
  fd.paid_medical,
  fd.paid_expense,
  fd.paid_total,
  fd.outstanding_claim,
  fd.outstanding_medical,
  fd.outstanding_expense,
  fd.outstanding_total,
  fd.recovered_claim,
  fd.recovered_medical,
  fd.recovered_expense,
  fd.recovered_total,
  fd.is_current,
  fd.valued_as_of
FROM IDENTIFIER(:source_catalog || '.published.loss_claims_financial_detail') AS fd
LEFT JOIN IDENTIFIER(:catalog || '.' || :transform_schema || '.t_claim') AS tc
  ON fd.claim_id = tc.claim_id;

CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :transform_schema || '.t_claim_financials') (
  CONSTRAINT incurred_equals_paid_plus_outstanding EXPECT (abs(incurred_total - (paid_total + outstanding_total)) <= 0.005),
  CONSTRAINT amounts_not_negative EXPECT (paid_total >= 0 AND outstanding_total >= 0 AND incurred_total >= 0),
  CONSTRAINT known_currency EXPECT (currency_code IN ('USD', 'GBP', 'EUR')) ON VIOLATION DROP ROW,
  CONSTRAINT claim_exists EXPECT (claim_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT is_current EXPECT (coalesce(is_current, false)) ON VIOLATION DROP ROW
)
COMMENT "Current curated claim balances in native currency (incurred, paid, outstanding, recovered and their claim/medical/expense components). Grain: loss_claims_financial_detail_id (claim x participation x currency)."
AS
SELECT * EXCEPT (source_claim_id)
FROM t_claim_financials_candidates;

CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :transform_schema || '.t_claim_financials_quarantine')
COMMENT "Financial detail rows dropped from t_claim_financials, with _failed_expectations (rule names) and _ingested_at. claim_id holds the source claim id."
AS
SELECT *
FROM (
  SELECT
    * EXCEPT (claim_id, source_claim_id),
    source_claim_id AS claim_id,
    filter(
      array(
        CASE WHEN NOT coalesce(currency_code IN ('USD', 'GBP', 'EUR'), false) THEN 'known_currency' END,
        CASE WHEN claim_id IS NULL THEN 'claim_exists' END,
        CASE WHEN NOT coalesce(is_current, false) THEN 'is_current' END
      ),
      x -> x IS NOT NULL
    ) AS _failed_expectations,
    current_timestamp() AS _ingested_at
  FROM t_claim_financials_candidates
)
WHERE size(_failed_expectations) > 0;
