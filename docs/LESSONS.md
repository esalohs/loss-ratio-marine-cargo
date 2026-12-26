# Lessons: loss_ratio_marine_cargo

* Line of business: unknown
* SDK: 0.1.16
* Date: 2026-12-26

## Lessons

### 1. Empty exception tables make benchmark questions unscorable
* Step: waves 6 to 13, benchmark authoring and tuning on the excluded-records view
* What happened: every data rule passed on the development data, so the excluded-records table and its metric view were empty. Questions about it could not be confirmed by the scorer and stayed failed through every tuning iteration.
* Fix: seed a small set of known-bad test rows before benchmarking, or mark questions on empty views as needs_review when the benchmark is written. The owner accepted them as benchmark defects at Gate 3.
* Scope: general

### 2. Strict SQL-shape scoring penalises valid cross-view answers
* Step: waves 7 to 13, benchmark evaluation of cross-view questions
* What happened: correct cross-view answers built with CTEs were scored bad for aliases, extra columns or extra null filters, and results varied between runs.
* Fix: grade cross-view questions on result values rather than SQL shape, and keep them out of the tuning stop rule until scoring is stable.
* Scope: general

### 3. Small benchmarks oscillate inside the noise band
* Step: waves 8 to 13, tuning iterations and the asymptote stop rule
* What happened: six tuning plans moved tuning accuracy up and down within about one standard error with no trend, so the stop rule never reached the asymptote and tuning ended exhausted.
* Fix: expect owner acceptance when the noise band is wider than the remaining gains; stop tuning metric views once failures are scoring or data artefacts.
* Scope: general

### 4. Accept the tuning curve after the last iteration
* Step: wave 13, owner acceptance of the tuning curve
* What happened: the owner acceptance file covered the curve up to an earlier iteration, then another iteration ran, so the acceptance had to be asked again at Gate 3.
* Fix: run the accept-tuning command only after the final iteration, or re-run it whenever the accuracy history grows.
* Scope: general

### 5. Resolve placeholder dates in the domain context at Gate 1
* Step: wave d3, pipeline design and Gate 1 review
* What happened: the domain context left the valuation date as a placeholder. The owner asked for the claims valuation date, which needed a second Gate 1 round.
* Fix: derive the valuation date from the latest claims valuation in the data at every run, and ask the rule as a choice in the first Gate 1 round.
* Scope: line_of_business

### 6. Confirm class of business against the data, not the brief
* Step: wave d3, design scope questions
* What happened: the domain context described hull, liability and cargo earning rules, but the sources held cargo business only and every policy was an annual term.
* Fix: profile class of business and policy term early and ask the owner to confirm the cargo-only scope, so unused earning rules are not built.
* Scope: line_of_business

### 7. Gate row-count checks need an exemption for exception tables
* Step: wave d6, pipeline converge gate
* What happened: the published excluded-records table correctly had no rows, but the gate wording required more than zero rows for every published table.
* Fix: name quarantine and exception tables in the gate as allowed to be empty, rather than inventing failing rows.
* Scope: general

### 8. Check sign-off dates when recording a gate
* Step: wave d8, recording Gate 2
* What happened: the Gate 2 sign-off date was earlier than the date the round was written. The review check accepted it.
* Fix: have the review check warn when a sign-off date is before the round was created.
* Scope: general

### 9. Rounds with no change requests still pass through rework
* Step: waves a2, r1 and r2 after Gate 3 approval
* What happened: Gate 3 was approved with no change requests, and the rework and re-evaluation waves ran only to record that nothing changed.
* Fix: none needed; the empty rework round is cheap and keeps the record complete.
* Scope: project
