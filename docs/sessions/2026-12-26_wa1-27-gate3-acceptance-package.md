# Session 27 (wave a1): Gate 3 acceptance package

Run 837620668902149 (job 748118729338354, task wa1_session), branch genie-build-development-v4, mode edit, 2026-12-26. Skill: genie-build-session-runner (UC skill lookup failed; followed the bundle fallback SKILL.md). SDK `genie_ontology_modeled_knowledge_sdk` `__version__` 0.1.16 (installed wheel from releases/0.1.16).

## Problems and root causes

* Tuning ended `exhausted` at 58.0% tuning / 65.7% holdout (59.9% overall, target 70% not met). Root causes per `tuning_summary.md`: the `excluded_records` view is empty on development data (needs_review questions), strict SQL-shape scoring on cross-view questions, and run-to-run variance.
* `owner_acceptance.md` accepts only the 6-entry curve (to iteration 5, reason "test accepting"); history now has 7 entries. Raised as question `tuning_curve_acceptance`.
* Classification differences between `tuning_summary.md` and `iterations/06.md` for x-027 and b-114: both treated as benchmark defects (as in `iterations/06.md`), with the difference stated in the README.

## Changes

* `reviews/gate3-acceptance/round-1/README.md`: assets built, benchmark score per iteration, tuning acceptance, remaining failures by class, report simulation (32/32), domain tag check, Pages, publish Pages, earlier decisions, development-data caveat.
* `reviews/gate3-acceptance/round-1/questions.yaml`: 21 questions, all answers null, sign_off null. 3 choice (`publish_pages`, `tuning_curve_acceptance`, `a035_top_claim_grain`), 17 finding (14 empty-data benchmark defects: a-041, a-042, a-043, a-044, a-045, a-046, a-049, b-022, b-105, b-107, b-110, b-112, b-116, x-027; 3 scoring-strictness defects: a-048, b-028, b-114), 1 free_text (`other_changes`). Every finding has a `changes.fix` entry (kind benchmark).

## Decisions

* Round 1 (no earlier gate3 round existed).
* No report-simulation finding: 32/32 passed.
* No domain-tag finding: tag key `CRB Marine/Cargo` (domain 2f580409-90c9-411e-a608-cec1651846a2); UC tag assignments empty for the published/metric view schema and the 3 metric views, workspace tag assignments empty for Genie space 01f20090667317c8ba2ac16cadf5937e (the APIs return 404 for missing objects, so empty means no tags).
* No Page ownership finding: `pages_results.md` lists 0 skipped Pages.
* Join issue, synonym gap, filter/edge variance and unit/format failures are not asked one by one (not ambiguity or benchmark defect); covered by `tuning_curve_acceptance` and `other_changes`.

## Checks

* Status files 17.json, 18.json, wave_13_gate_result.json, wave_14_gate_result.json: status pass.
* questions.yaml read back through the workspace API: validates against `review_questions.schema.json` (SDK 0.1.16), byte-identical to the validated text.
* `decisions.findings_without_fix_change(sheet)` returned [].
* All answers and sign_off fields null; every evidence anchor exists in README.md; every choice and free_text has rationale, depends_on, scope; `publish_pages` options yes/no/later and text names promote and precedents.

## Files

* reviews/gate3-acceptance/round-1/README.md
* reviews/gate3-acceptance/round-1/questions.yaml
* docs/sessions/2026-12-26_wa1-27-gate3-acceptance-package.md
* .build-status/837620668902149/27.json

## Requests

None.
