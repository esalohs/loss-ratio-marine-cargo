---
term: Data Quality Exceptions (Excluded and Flagged Records)
synonyms: [Data Quality Exceptions, Excluded Records, Flagged Records, Exception Records]
domain: marine_cargo_loss_ratio
subdomain: data_quality_controls
related_terms: [Gross Incurred Loss Ratio, Earned Premium]
sources: []
---
## Definition

Records that the loss ratio pipeline removed from the calculation (action 'excluded': claims with no matching policy, inconsistent claim or financial rows, non-current participations, missing currency, no FX rate, invalid policy period) or kept but listed for review (action 'flagged': loss date outside the policy period, zero or negative earned premium, broker-office client). Each exception is one row per source table, record and rule, with a plain-language reason.

## Business context

The exceptions list is the audit trail of the loss ratio: it shows what was left out or questioned and why. It may be empty. An empty list means every data quality rule passed for the requested scope, so zero excluded or flagged records is a valid and correct answer, not missing data. Questions such as "which records were excluded" or "were any policies flagged" are answered by running the count query on the exceptions metric view grouped by the requested dimension; when it returns no rows, the answer is that there are none.

## Data usage

Metric view: mv_marine_cargo_loss_ratio_excluded_records (measures Exception Record Count, Excluded Record Count, Flagged Record Count, Has Exceptions; dimensions Source Table, Record ID, Policy ID, Claim ID, Underwriting Year, Rule, Action, Reason). Source table: published excluded_records.
