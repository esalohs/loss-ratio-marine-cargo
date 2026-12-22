---
term: Loss Ratio
synonyms: [LR, claims ratio]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Incurred Loss, Earned Premium, Gross Loss Ratio, Net Loss Ratio]
sources: ['https://content.naic.org/glossary-insurance-terms?id=37', 'https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf']
---
## Definition

Loss ratio is the ratio of incurred losses to earned premium for the same period and portfolio ([NAIC Glossary of Insurance Terms](https://content.naic.org/glossary-insurance-terms?id=37)).

## Business context

The request asks for loss ratio by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD. Market cargo loss ratios have run about 45-55% in Europe and Asia in recent underwriting years ([IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf)).

## Data usage

Source tables: raw.pas_policy, raw.eclipse_loss, published.claims_stats_policy_summary (loss_ratio, incurred_usd, gross_premium_usd).
Proxy: denominator is booked gross premium at carrier share, not earned or final adjusted premium; no earned premium column exists in the sources.
