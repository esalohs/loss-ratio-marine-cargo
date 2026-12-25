# Extraction: client_incurred_claims

* Status: **pass**
* Folder: `/Volumes/crb_we_marine_uat/raw/controls/claims/incurred_by_client/pdf`
* Control table: `crb_we_marine_uat.dev_ethan_lee_marine_cargo_transform._control_client_incurred_claims`
* Run: rows written
* Date: 2026-12-25

## Files

| Statements | Parsed this run | Reused (unchanged) | Not parsed yet (dry run) |
| --- | --- | --- | --- |
| 43 | 43 | 0 | 0 |

## Checks

| Check | Statements failed |
| --- | --- |
| parse | 0 |
| table | 0 |
| page_fields | 0 |
| numbers | 0 |
| null_keys | 0 |
| cross_foot | 0 |
| identities | 0 |
| duplicate_keys (all statements) | 0 key(s) |

## Rows

| Rows | Statements with rows | Distinct keys | Printed total rows checked |
| --- | --- | --- | --- |
| 220 | 43 | 220 | 110 |

## Columns

| Control column | Read from |
| --- | --- |
| `underwriting_year` | table header Underwriting year |
| `currency_code` | table header Currency |
| `paid` | table header Paid |
| `outstanding` | table header Outstanding |
| `incurred` | table header Incurred |
| `client_id` | statement text (pdf.page_fields) |

Lineage columns: `source_file`, `sha256`, `page` (from 0), `table_index`, `row_index`.
