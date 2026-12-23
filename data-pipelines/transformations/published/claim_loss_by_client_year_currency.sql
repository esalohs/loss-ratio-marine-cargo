-- claim_loss_by_client_year_currency (published): native-currency claim
-- totals at the grain of the authoritative control client_incurred_claims.
-- Design: docs/design/pipeline_design.md, claim_loss_by_client_year_currency.
-- Gate 1: control_client_incurred_claims = accept (session 26 reconciles this
-- table to the control on client_id, underwriting_year, currency_code;
-- tolerance relative 0.001 / absolute 1.0); claim_amount_source =
-- curated_financial_detail; client_grain = local_party;
-- underwriting_year_definition = policy_inception_year.

CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :published_schema || '.claim_loss_by_client_year_currency')
COMMENT "Incurred, paid and outstanding claim totals in native currency per client (local party id), underwriting year (policy inception year) and currency; the grain of the client_incurred_claims control. Grain: client_id x underwriting_year x currency_code."
AS
SELECT
  CAST(tc.client_party_id AS STRING) AS client_id,
  tc.client_party_id,
  tc.underwriting_year,
  f.currency_code,
  sum(f.incurred_total) AS incurred,
  sum(f.paid_total) AS paid,
  sum(f.outstanding_total) AS outstanding,
  count(DISTINCT f.claim_id) AS claim_count
FROM IDENTIFIER(:catalog || '.' || :transform_schema || '.t_claim_financials') AS f
INNER JOIN IDENTIFIER(:catalog || '.' || :transform_schema || '.t_claim') AS tc
  ON f.claim_id = tc.claim_id
GROUP BY ALL;
