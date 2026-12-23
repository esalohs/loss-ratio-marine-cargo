# Mismatches: client_incurred_claims

Session 26 (wave d7), run 221044510330591, 2026-12-23. Build check on possibly development data.

**Mismatch groups: none.** All 220 control keys (client x underwriting year x currency) are in the published table, none is extra, and every key is exact on incurred, paid and outstanding (largest difference 0.00, tolerance relative 0.001 / absolute 1.0).

Causes checked and ruled out:

| Possible cause | Check | Rows involved |
| --- | --- | --- |
| Quarantined rows | 6 quarantine tables, all expectations 0 failed / 0 dropped | 0 |
| Unmatched joins | Full outer join on the three keys: 0 only in control, 0 only in published | 0 |
| Currency | Compared in native currency; currency totals equal for EUR, GBP, USD | 0 |
| Timing against as_of | Claim financials valued as of 2026-12-20 = control as_of | 0 |
| Rule choice | Design rule (financial detail by local party, inception year, currency) reproduces every key; independent interest-layer path also gives 220/220 | 0 |
| Extraction | 43/43 statements parsed, 0 failed checks (`../controls/client_incurred_claims_extraction.md`) | 0 |

No key needs a `source_file` / `page` lookup because none mismatches.
