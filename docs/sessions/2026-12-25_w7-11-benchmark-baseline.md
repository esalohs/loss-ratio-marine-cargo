# Session 11 (wave 7): Benchmark Baseline & Tuning Plan 01

Run 704719560704888, job 748118729338354, task w7_session, mode edit (allow_execute, allow_deploy), continuation 0, 2026-12-25. Status: pass.

The UC skill `genie_build_session_runner` could not be loaded, so the bundle fallback SKILL.md was followed. Skill `ontology-tuning` loaded by name (Genie Code user skill). Branch checked read-only via the Repos API: genie-build-development-v4 at 753ddf9ea1b6. SDK `genie_ontology_modeled_knowledge_sdk` `__version__` 0.1.16, installed from the released wheel. Protocol constants in the module match the skill table.

## Work done

1. **Load and split.** Loaded 147 benchmark questions from `docs/tuning/benchmark/` (group_a 51, group_b 51, cross_view 45). Coverage check: 0 problems. Assigned splits with `benchmark.assign_splits` (deterministic, HOLDOUT_SHARE 0.2): 112 tuning, 35 holdout. Wrote `docs/tuning/splits.json`.
2. **Add benchmarks to agent.** Added all 147 questions as benchmarks to `ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json` via `benchmark.to_space_benchmarks`. Rendered with `geniespace render --params docs/registration/resolved_target.json --check` (exit 0, 3 identifiers resolve). `validate_space` returned no problems.
3. **Deploy.** `bundle validate --strict --target dev` passed. `bundle deploy --target dev` updated `genie_spaces.marine_cargo_loss_ratio_agent` (owner-approved `bundle.deploy` on ontology-genie-agents dev target). Space 01f20090667317c8ba2ac16cadf5937e updated 2026-12-25T18:55:56Z with 147 benchmarks.
4. **Baseline evaluation.** `benchmark.run_eval` (eval run `01f20094dd2b148cb75ccb566fe557ec`, started 2026-12-25T18:56:16Z, DONE): 147 questions, 93 matches_expected, 12 needs_review, 0 unit_mismatch, 0 errors. `benchmark.score` with splits:
   - Tuning: 70/112 = 62.5%
   - Holdout: 23/35 = 65.7%
   - `passes_gate`: False
   Wrote `docs/tuning/accuracy_history.json` (baseline entry) and `docs/tuning/iterations/00_baseline.md`.
5. **Tuning plan.** Triaged all 42 tuning-split failures (holdout not read). Categories: Join issue 23, Filter/edge 15, Synonym gap 2, Ambiguity 2. Wrote `docs/tuning/tuning_plan_01.md` with 13 actions, all at the metric view layer (steps 1-5):
   - Cross-view join pattern comment on all 3 views (23 questions)
   - excluded_records: empty-table comment, Action dimension comment, Rule synonyms, Excluded Record Count synonym (15 questions)
   - claim_financials: Outstanding Reserves comment for view routing, single-largest-claim comment (2 questions)
   - policy: Claim Count comment for view routing, Is Immature filter comment, Valuation Date comment, Gross Incurred Loss Ratio edge-case comment (6 questions)
   No agent-layer changes in this plan. No holdout question cited.

## Scoring definition

Quoted from `benchmark.py` docstring as recorded in `iterations/00_baseline.md`.

## Checks

| Check | Result |
| --- | --- |
| benchmark.coverage (147 questions, 3 views) | pass (0 problems) |
| render --check (ontology-genie-agents) | pass (exit 0) |
| validate_space (rendered agent) | pass (no problems) |
| bundle validate --strict (ontology-genie-agents, dev) | pass |
| bundle validate --strict (ontology-metric-views, dev) | pass |
| bundle deploy (ontology-genie-agents, dev) | pass |
| baseline_results (eval run after build start, accuracy_history.json) | pass |
| tuning_plan_01 (every failed tuning question classified, no holdout cited) | pass |

## Files

* docs/tuning/splits.json (new)
* docs/tuning/accuracy_history.json (new)
* docs/tuning/iterations/00_baseline.md (new)
* docs/tuning/tuning_plan_01.md (new)
* ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json (updated: benchmarks added)

Assets: Genie space 01f20090667317c8ba2ac16cadf5937e updated (bundle ontology-genie-agents, dev). No Git command, no memory write.

## For later sessions

* Tuning plan 01 has 13 MV-layer actions. Session 12 (iteration 1) applies them: synonyms and comments on the three metric views, then re-registers if YAML changed, redeploys agents, re-evaluates.
* Baseline accuracy 62.5% tuning / 65.7% holdout. The dominant failure mode is cross-view join pattern (23/42 failures); the cross-view comment is the highest-leverage single change.
