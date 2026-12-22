---
term: General Average
synonyms: [GA]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Particular Average, Loss]
sources: ['https://www.lloyds.com/help/glossary-and-acronyms', 'https://comitemaritime.org/work/york-antwerp-rules-yar/', 'https://iumi.com/wp-content/uploads/2025/01/CMI_GA_Guidelines_and_Security_Forms_6422a6b569b3d.pdf']
---
## Definition

General average is a reasonable sacrifice or expenditure made at a time of peril for the common safety of ship and cargo, shared by all interests in proportion to their values ([Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms)).

## Business context

Governed by the York-Antwerp Rules 2016 ([York-Antwerp Rules (YAR) - CMI](https://comitemaritime.org/work/york-antwerp-rules-yar/)); adjustment takes years after security is collected ([CMI GA Guidelines and Security Forms](https://iumi.com/wp-content/uploads/2025/01/CMI_GA_Guidelines_and_Security_Forms_6422a6b569b3d.pdf)). The request tracks GA claims separately.

## Data usage

Source tables: raw.eclipse_loss (ClaimType, ClaimDescription), published.loss_claims (cause_of_loss_code, description).
Proxy: no explicit GA flag in metadata; the identifying code comes from EDA.

## Values from EDA

values_from_eda: true

Code values for `ClaimType` (raw.eclipse_loss) and `cause_of_loss_code` (published.loss_claims) are not documented in the metadata. Deep EDA lists the observed values; their meanings are not guessed here.
