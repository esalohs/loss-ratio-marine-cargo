-- claim_financials: one row per t_claim_financial row, in native currency and
-- USD, so Gate 2 can reconcile the client_incurred_claims control (keys
-- client_party_id = control client_id, underwriting_year, currency_code).
CREATE OR REFRESH MATERIALIZED VIEW ${published_catalog}.${published_schema}.claim_financials
COMMENT "Current claim financial positions per claim and currency, native and USD (paid, outstanding, recoveries, incurred). client_party_id is the client id of the incurred-by-client statements. Marine cargo only."
AS
SELECT
  f.loss_claims_financial_detail_id,
  f.claim_id,
  f.policy_id,
  f.client_party_id,
  f.underwriting_year,
  f.currency_code,
  c.class_of_business,
  c.claim_status_code,
  f.paid,
  f.outstanding,
  f.recoveries,
  f.incurred,
  f.paid_usd,
  f.outstanding_usd,
  f.recoveries_usd,
  f.incurred_usd,
  f.valued_as_of
FROM t_claim_financial f
JOIN t_claim c
  ON c.claim_id = f.claim_id
WHERE c.class_of_business = 'cargo';
