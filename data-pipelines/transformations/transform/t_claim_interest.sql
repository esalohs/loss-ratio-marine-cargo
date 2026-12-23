-- t_claim_interest (transform): claim balances split by interest section
-- (cargo, expenses, general average). Design: docs/design/pipeline_design.md,
-- t_claim_interest. Gate 1: general_average_split = interest_section_of_claim.
-- Source rows are summed to (broker claim, currency, interest) and matched to
-- t_claim on the long-form broker claim number.

CREATE TEMPORARY VIEW t_claim_interest_candidates
COMMENT "int__eclipse_claims_rebuilt summed to broker claim x currency x interest and matched to t_claim, before the t_claim_interest drop expectations."
AS
WITH src AS (
  SELECT
    trim(BrokerClaimNumber) AS broker_claim_number,
    trim(CurrencyCode) AS currency_code,
    trim(interest) AS interest,
    sum(paid_indemnity + paid_fees) AS paid,
    sum(outstanding) AS outstanding
  FROM IDENTIFIER(:source_catalog || '.transform.int__eclipse_claims_rebuilt')
  GROUP BY ALL
)
SELECT
  tc.claim_id,
  src.broker_claim_number,
  src.currency_code,
  src.interest,
  src.interest = 'general average' AS is_general_average,
  src.paid,
  src.outstanding,
  src.paid + src.outstanding AS incurred
FROM src
LEFT JOIN IDENTIFIER(:catalog || '.' || :transform_schema || '.t_claim') AS tc
  ON src.broker_claim_number = tc.broker_claim_number;

CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :transform_schema || '.t_claim_interest') (
  CONSTRAINT known_interest EXPECT (interest IN ('cargo', 'expenses', 'general average')) ON VIOLATION DROP ROW,
  CONSTRAINT claim_exists EXPECT (claim_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT amounts_not_negative EXPECT (paid >= 0 AND outstanding >= 0)
)
COMMENT "Claim balances by interest section in native currency: paid (indemnity + fees), outstanding, incurred = paid + outstanding; is_general_average marks the general average section. Grain: claim_id x currency_code x interest."
AS
SELECT
  claim_id,
  currency_code,
  interest,
  is_general_average,
  paid,
  outstanding,
  incurred
FROM t_claim_interest_candidates;

CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :transform_schema || '.t_claim_interest_quarantine')
COMMENT "Interest rows dropped from t_claim_interest, with _failed_expectations (rule names) and _ingested_at."
AS
SELECT *
FROM (
  SELECT
    *,
    filter(
      array(
        CASE WHEN NOT coalesce(interest IN ('cargo', 'expenses', 'general average'), false) THEN 'known_interest' END,
        CASE WHEN claim_id IS NULL THEN 'claim_exists' END
      ),
      x -> x IS NOT NULL
    ) AS _failed_expectations,
    current_timestamp() AS _ingested_at
  FROM t_claim_interest_candidates
)
WHERE size(_failed_expectations) > 0;

-- ties_to_financials: per claim x currency, the interest rows sum to the
-- curated balances within 1.0 (warn). It compares two datasets, so it sits on
-- a private check view with one row per claim x currency. The two totals are
-- temporary views because a pipeline dataset read through IDENTIFIER()
-- resolves only in a top-level FROM, not inside a CTE.
CREATE TEMPORARY VIEW t_claim_interest_ties_interest
COMMENT "t_claim_interest paid and outstanding per claim x currency."
AS
SELECT claim_id, currency_code, sum(paid) AS interest_paid, sum(outstanding) AS interest_outstanding
FROM IDENTIFIER(:catalog || '.' || :transform_schema || '.t_claim_interest')
GROUP BY claim_id, currency_code;

CREATE TEMPORARY VIEW t_claim_interest_ties_financials
COMMENT "t_claim_financials paid and outstanding per claim x currency."
AS
SELECT claim_id, currency_code, sum(paid_total) AS financials_paid, sum(outstanding_total) AS financials_outstanding
FROM IDENTIFIER(:catalog || '.' || :transform_schema || '.t_claim_financials')
GROUP BY claim_id, currency_code;

CREATE OR REFRESH PRIVATE MATERIALIZED VIEW t_claim_interest_ties_check (
  CONSTRAINT ties_to_financials EXPECT (
    abs(coalesce(interest_paid, 0) - coalesce(financials_paid, 0)) <= 1.0
    AND abs(coalesce(interest_outstanding, 0) - coalesce(financials_outstanding, 0)) <= 1.0
  )
)
COMMENT "Check: t_claim_interest totals per claim x currency against t_claim_financials."
AS
SELECT
  coalesce(i.claim_id, f.claim_id) AS claim_id,
  coalesce(i.currency_code, f.currency_code) AS currency_code,
  i.interest_paid,
  f.financials_paid,
  i.interest_outstanding,
  f.financials_outstanding
FROM t_claim_interest_ties_interest AS i
FULL OUTER JOIN t_claim_interest_ties_financials AS f
  ON i.claim_id = f.claim_id AND i.currency_code = f.currency_code;
