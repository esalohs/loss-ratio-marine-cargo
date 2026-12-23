# Lessons: loss_ratio_marine_cargo

* Line of business: marine_cargo
* SDK: 0.1.14
* Date: 2026-12-23

## Lessons

### 1. Read pipeline datasets at the top level, not inside a CTE
* Step: wave d6, pipeline converge
* What happened: The first pipeline update failed at analysis because pipeline datasets read through a parameterised table name inside a CTE were looked up in the catalog instead of the pipeline graph.
* Fix: Move each such read into its own top-level temporary view with explicit group keys; the logic stays the same.
* Scope: line_of_business

### 2. Keep one finding per change request in the confirm round
* Step: wave r2, confirm round
* What happened: The first confirm sheet grouped several rework requests into fewer findings, so the gate could not match each request to an answer.
* Fix: Write one finding per request and check the sheet before sign-off.
* Scope: line_of_business

### 3. Benchmark expected results must not be empty
* Step: tuning and Gate 3 rework
* What happened: A benchmark question whose expected result was empty was graded needs_review on every run, whatever the agent answered.
* Fix: Reword such questions so the expected result is a value (for example a count expected to be zero).
* Scope: line_of_business

### 4. Expected SQL should return only what the question asks for
* Step: tuning and Gate 3 rework
* What happened: Expected SQL that returned extra columns, or a name without its key, made correct agent answers fail the grader.
* Fix: Match the expected columns to the question, and return the key with the name when names can repeat.
* Scope: line_of_business

### 5. Flags at policy grain mislead client-level questions
* Step: report simulation, Gate 3
* What happened: The agent counted clients without claims using a per-policy claims flag and over-counted clients that hold several policies.
* Fix: Say the grain in the flag comment and add a client-level measure for the client question.
* Scope: line_of_business

### 6. Expose the FX rate used for converted amounts
* Step: report simulation, Gate 3
* What happened: Users asked which rate converted claim amounts to USD and the semantic layer did not expose it.
* Fix: Add the rate as a dimension with a comment naming the rate type and rate date rule; check that a new rate dimension does not change answers to other currency questions.
* Scope: line_of_business

### 7. Loss ratio views only hold clients with policies
* Step: Gate 3 rework
* What happened: A question about all clients, including those with no policies, could not be answered from loss ratio views.
* Fix: Plan a client dimension view at design time when reports count clients regardless of policies.
* Scope: line_of_business

### 8. Judge small benchmark drops against run variability
* Step: wave r2, re-evaluation
* What happened: The tuning score fell by slightly more than the full-round threshold on unchanged code, which forced a full confirm round.
* Fix: Compare the drop with the standard error of the split and with an earlier run on the same code before treating it as a regression.
* Scope: line_of_business
