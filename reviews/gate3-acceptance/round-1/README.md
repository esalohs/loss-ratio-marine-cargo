# Gate 3 (acceptance), round 1: loss_ratio_marine_cargo

Written by session 27 (wave a1), build run 837620668902149, 2026-12-26, branch genie-build-development-v4. Answer every question in `questions.yaml`, set `sign_off`, commit, push, then run `wtw-agentic-de continue`.

**Read this first: the scores below were measured on development data** (sources in `crb_we_di_dev`, published tables in the dev schema `crb_we_marine_uat.dev_ethan_lee_marine_cargo_published`). They are build checks that the semantic layer and agent work. They are not client results.

## What was built

| Asset | What | Where the record is |
|---|---|---|
| Pipeline | Lakeflow Spark Declarative Pipeline `loss_ratio_marine_cargo_pipeline` (resource `de_pipeline`, dev). Published tables profiled for the semantic layer: `policy_loss_ratio`, `claim_financials`, `loss_ratio_by_year_class`, `excluded_records` | `data-pipelines/`, `docs/design/pipeline_design.md`, `docs/data_profiles/published/` |
| Reconciliation | Gate 2 round 1 approved with no findings: no mismatch on the authoritative control and no expectation rejections | `docs/reconciliation/results.md`, `reviews/gate2-data/round-1/` |
| Metric views (3) | `mv_marine_cargo_loss_ratio_policy` (underwriting), `mv_marine_cargo_loss_ratio_claim_financials` (claims), `mv_marine_cargo_loss_ratio_excluded_records` (data quality controls). `register_metric_views` run 280333618209598 SUCCESS, smoke and cardinality tests SUCCESS; re-registered after tuning (run 189853533413430 SUCCESS) | `docs/registration/registration_results.md` |
| UC Pages (27, all DRAFT) | 26 glossary terms from `docs/semantics/` plus `Data Quality Exceptions` added in tuning, in Discover domain `2f580409-90c9-411e-a608-cec1651846a2`. No Page skipped as `other_writer` or `exists_not_owned`. No shared term was created as a Page | `docs/pages/pages_results.md` |
| Genie Agent (1) | `marine_cargo_loss_ratio_agent`, space `01f20090667317c8ba2ac16cadf5937e` (dev), over the 3 metric views. Probe question answered with a SUCCEEDED query | `docs/deployment/deployment_results.md` |

## Benchmark scores

147 questions (112 tuning, 35 holdout), frozen after the baseline. Source: `docs/tuning/tuning_summary.md`, `docs/tuning/accuracy_history.json`.

| Iteration | Tuning | Holdout |
|---|---|---|
| 0 baseline | 62.5% (70/112) | 65.7% (23/35) |
| 1 | 66.1% (74/112) | 60.0% (21/35) |
| 2 | 65.2% (73/112) | 71.4% (25/35) |
| 3 | 58.0% (65/112) | 65.7% (23/35) |
| 4 | 56.2% (63/112) | 62.9% (22/35) |
| 5 | 62.5% (70/112) | 68.6% (24/35) |
| 6 | 58.0% (65/112) | 65.7% (23/35) |

The accuracy target (70%, reported, not gated) was not met: latest overall 59.9% (88/147). `benchmark.asymptote` reports `exhausted` (6 tuning plans applied, curve oscillating between 56% and 66% with no trend). Iteration 6 tuning split by view: claim_financials 19/20, policy 24/27, excluded_records 10/26, cross-view 12/39.

Agent layer: 1 text instruction (for a-035, with an exhaustion record in `tuning_plan_04.md`), 0 example SQL. All other changes are on the metric views.

## Tuning acceptance

`docs/tuning/owner_acceptance.md` (dated 2026-12-25, reason "test accepting") accepts the asymptote output for 6 history entries (baseline to iteration 5: 62.5% tuning, 68.6% holdout). The current history has 7 entries: iteration 6 fell to 58.0% tuning and 65.7% holdout, and the asymptote is now `exhausted` (session 17 revalidation summary, `docs/sessions/2026-12-26_w13-17-owner-acceptance-revalidation.md`). Question `tuning_curve_acceptance` asks whether you accept the current curve.

## Remaining failures

47 tuning-split questions failed in iteration 6 (`docs/tuning/iterations/06.md`). By class (`tuning_summary.md`; where `iterations/06.md` classes a question differently, both are named):

| Class | Questions | Asked here |
|---|---|---|
| Benchmark defect (data): the `excluded_records` view has no rows, so the scorer cannot confirm structurally correct SQL | a-041, a-042, a-043, a-044, a-045, a-046, a-049, b-022, b-105, b-107, b-110, b-112, b-116, and x-027 (listed under join issue in the summary, as benchmark defect in `iterations/06.md`) | one `finding` each, see [Empty excluded records](#empty-excluded-records) |
| Benchmark defect (scoring strictness): functionally equivalent SQL scored BAD | a-048 (try_divide vs NULLIF), b-028 (CTE with LAG), b-114 (redundant `Action` filter; filter / edge in the summary, scoring strictness in `iterations/06.md`) | one `finding` each, see [Scoring strictness](#scoring-strictness) |
| Ambiguity (top-N grain) | a-035 | `choice`, see [a-035 top claim grain](#a-035-top-claim-grain) |
| Join issue (SQL shape): valid cross-view SQL scored BAD for aliasing, extra columns or `IS NOT NULL` filters; strongly run-to-run variable | x-001, x-002, x-004, x-006, x-008, x-009, x-010, x-013, x-014, x-016, x-018, x-022, x-024, x-028, x-029, x-030, x-032, x-033, x-035, x-036, x-038, x-039, x-040, x-042, x-043 | not asked one by one (not ambiguity or benchmark defect); covered by `tuning_curve_acceptance` and `other_changes` |
| Synonym gap | x-015 | as above |
| Filter / edge (run-to-run variance) | b-111, b-115 | as above |
| Unit / format (x100) | b-032 | as above |

## Empty excluded records

The pipeline writes `excluded_records` from the exclusion rules you chose at Gate 1 (`exclusion_rules`, `loss_date_outside_period: keep_and_flag`). On the development data no record hits a rule, so the table and its metric view are empty (`tuning_summary.md`). For these questions the agent's SQL matches the expected SQL but both return no rows, so the scorer marks them `needs_review` (a-043 was scored BAD). Their answer, "no exceptions", is correct for this data.

Answers per finding: `accept` keeps the question as it is, and it counts as failed until the data has exceptions. `fix` changes the benchmark so the question is reviewed by its SQL, not its empty result, until the data has exceptions (wave r1, benchmark change). `investigate` asks for a manual look at the iteration 6 answer before you decide.

## Scoring strictness

a-048, b-028 and b-114 return SQL that gives the same result as the expected SQL in a different form. `fix` adds the agent's form as an accepted answer in the benchmark. `accept` leaves the benchmark unchanged.

## a-035 top claim grain

a-035: "For the single largest claim by incurred, what are its policy id and policy number?" The benchmark reads it at claim grain (find the largest single claim, grouped by Claim ID, then return its policy). The agent answers at policy grain (group by policy, without Claim ID), which can name a different policy when one policy has several claims. Comment changes (iterations 1 and 3) and one agent instruction (iteration 4) did not fix it; an example SQL was reverted (`tuning_plan_04.md`, exhaustion record).

## Report simulation

Session 18 (this build run) ran 4 report personas (underwriting, claims, finance, account executive), 8 turns each in one Genie conversation per report, graded against ground-truth SQL written before the reports ran: **32/32 = 100%** (target 80%). No answer failed, so there is no report-simulation finding. The ground-truth SQL reads the published tables, so it checks the agent against the pipeline output; reconciliation (Gate 2) checks the pipeline against the controls. Source: `docs/evaluation/report_simulation_results.md`.

## Domain tags

Build assets never carry the domain tag; only `wtw-agentic-de promote` tags the prod assets. Checked read-only on 2026-12-26: the Pages domain `2f580409-90c9-411e-a608-cec1651846a2` uses tag key `CRB Marine/Cargo`. Tag assignments returned none for the schema `crb_we_marine_uat.dev_ethan_lee_marine_cargo_published` (the metric view and published schema), for each of the 3 metric views, and for the Genie space `01f20090667317c8ba2ac16cadf5937e`. (The API returns 404 for a missing schema or space, so an empty answer means no tags.) No build asset carries the domain tag, so there is no domain-tag finding. `docs/pages/domain_membership.md` is the dry-run plan only.

## Pages

All 27 Pages are DRAFT and were written by this build (`pages_results.md`). `pages_results.md` lists no `other_writer` or `exists_not_owned` skip, so there is no Page ownership finding.

## Publish Pages

The build never publishes Pages. `wtw-agentic-de promote` publishes the 27 Pages and the `Decisions: loss_ratio_marine_cargo` Page to prod. Publishing also makes this project's decisions available to future builds as precedents. Question `publish_pages` records your intent; it changes nothing in this build.

## Earlier decisions that shaped the result

From `reviews/decisions.yaml`:

* Gate 1 round 1: source tables `pas_policy`, `claim_policy`, `loss_claims`, `loss_claims_financial_detail`, `client_party`, `fx_rates` (`source_table_scope`); seven exclusion rules (`exclusion_rules`); cargo only, no hull and machinery or marine liability in the source (`class_of_business_rows`); pro rata daily earned premium as the denominator (`earned_premium_basis`); FX at the ECLIPSE rate type (`fx_rate_type`); allocated claims expenses already in paid and outstanding (`ace_treatment`); recoveries shown as zero (`recoveries_display`); underwriting year from policy inception (`underwriting_year_basis`); latest two years immature (`immature_years`); claims with a loss date outside the policy period kept and flagged (`loss_date_outside_period`); all claims counted (`claim_count_basis`); client keyed on party id (`global_party_id_fan_out`: accept); precedents from seed_cargo_demo: currency conversion changed to one fixed rate, IBNR excluded, earned premium denominator carried over, net of reinsurance not applicable.
* Gate 1 round 2: premium earned to the latest claims valuation date (`valuation_date`, `valuation_date_rule`).
* Gate 2 round 1: approved, no findings.

## Other changes

Use `other_changes` for anything else you want changed before acceptance (a measure, a glossary term, the agent's description, a cross-view failure you want fixed). Name the asset and the change.
