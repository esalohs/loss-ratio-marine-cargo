---
term: Net Loss Ratio
synonyms: [loss ratio net of recoveries]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Loss Ratio, Net Incurred Loss, Recoveries]
sources: ['https://assets.kpmg.com/content/dam/kpmg/pdf/2014/10/pc-actuarial-insights-oct-14.pdf']
---
## Definition

Net loss ratio (net of recoveries) is incurred loss after salvage, subrogation and other recoveries divided by premium.

## Business context

Insurers may carry reserves net of salvage and subrogation or gross with recoveries tracked separately ([Salvage/Subrogation Is Manageable Revenue](https://assets.kpmg.com/content/dam/kpmg/pdf/2014/10/pc-actuarial-insights-oct-14.pdf)). Not to be confused with net of reinsurance.

## Data usage

Source tables: raw.eclipse_loss (RecoverySalvage, RecoverySubrogation, RecoveryIndemnity, RecoveryEstimated), published.loss_claims_financial_detail (recovered_*), raw.pas_policy.
Proxy: same premium proxy as Loss Ratio.
