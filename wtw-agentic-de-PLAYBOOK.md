# loss_ratio_marine_cargo: playbook (wtw-agentic-de)

What to do, in order, from an empty repo to a build in prod. Tick each box (`[x]`) as you finish it: this file is yours, and `wtw-agentic-de init` never overwrites it. Branch `genie-build-development-v4`, SDK `0.1.16` (`wtw-agentic-de --version` prints the one you run). The tasks come first; the reference (how the build works, the waves, every command) is at the end. The full reference is `docs/quickstart-data-engineer.md` in the SDK repo.

Contents: [The stages](#the-stages) · [Set up (once)](#set-up-once) · [Build](#build) · [Reviews: how to fill them in](#reviews-how-to-fill-them-in) · [The three gates](#the-three-gates) · [Finish](#finish) · [Promote to prod](#promote-to-prod) · [Troubleshooting](#troubleshooting) · [Reference](#reference) · [Commands](#commands)

## The stages

The build stops at each diamond until you answer a review in Git. Steps are the numbered boxes below.

```mermaid
flowchart TD
  setup["Set up, steps 1-6<br/>init, deploy"] --> de["Data engineering, waves d0-d3<br/>inputs, research, profiling, join proofs, design"]
  de --> g1{"Gate 1: design<br/>wave d4, step 8"}
  g1 -- "another round or a change" --> de
  g1 -- approve --> pipe["Pipeline, waves d5-d7<br/>write, run, reconcile"]
  pipe --> g2{"Gate 2: data<br/>wave d8, step 9"}
  g2 -- "another round or a change" --> pipe
  g2 -- approve --> sem["Semantic layer, waves 2-14<br/>metric views, Pages, Genie Agent, benchmark, tuning, report simulation"]
  sem --> g3{"Gate 3: acceptance<br/>waves a1-a2, step 10"}
  g3 -- "a fix or another round" --> rw["Rework, waves r1-r2<br/>apply, redeploy, re-evaluate"]
  rw --> confirm{"Confirm round<br/>wave a3"}
  g3 -- "approve, no change" --> summary["Build summary<br/>docs/BUILD_SUMMARY.md"]
  confirm --> summary
  summary --> merge["Review and merge, step 11"]
  merge --> promote["Promote to prod, step 12"]
```

## Set up (once)

- [ ] **Step 1. Before you start.** From your platform admin: the SDK version, the SDK catalog and schema, and `READ VOLUME` on its `sdk_wheels` volume. On your side: Python 3.11 or later, Git, the Databricks CLI logged in (`databricks auth login --host <workspace url> --profile <profile>`), a Git credential in the workspace (User settings, Linked accounts; with the Databricks GitHub app, give it access to this repo), and this clone on a feature branch, never `main`.
- [ ] **Step 2. Install the SDK** in a virtual environment (keep `.venv/` out of the repo):
  ```bash
  python3 -m venv .venv && source .venv/bin/activate
  databricks fs cp dbfs:/Volumes/<sdk_catalog>/<sdk_schema>/sdk_wheels/releases/<version>/genie_ontology_modeled_knowledge_sdk-<version>-py3-none-any.whl /tmp/
  pip install /tmp/genie_ontology_modeled_knowledge_sdk-<version>-py3-none-any.whl
  wtw-agentic-de --version
  ```
- [ ] **Step 3. Get the templates:** `wtw-agentic-de init --profile <profile>` writes `project.yaml` and this playbook, then stops.
- [ ] **Step 4. Fill in `project.yaml`.** Replace every `<...>` value, brackets included: domain name, business request and domain context, sources, warehouse id, destination catalog, and the SDK catalog and schema. Uncomment the optional sections you need (reconciliation controls, Discover domain, readers, owners). Field reference: `docs/design/project-yaml.md` in the SDK repo.
- [ ] **Step 5. Check and push:** `wtw-agentic-de init` again. It checks `project.yaml` and the workspace (sources, warehouse, catalog, SDK wheel, control files), writes the run project, asks before it commits and pushes your branch, and creates the workspace Git folder the build runs from. Fix what it reports and rerun (see [Troubleshooting](#troubleshooting)). Rerun it whenever you change `project.yaml`.
- [ ] **Step 6. Deploy your build instance:** `wtw-agentic-de deploy` (expect 0 errors from the setup job). Rerun it after upgrading the SDK.

## Build

- [ ] **Step 7. Start the build:** `wtw-agentic-de build -f`. `-f` follows the run until it finishes, stops for a gate, or a wave fails, and says which. `wtw-agentic-de status -f` picks the latest run up again (Ctrl-C stops following, not the run). `wtw-agentic-de waves` lists every wave and where the gates are. A wave that fails prints a failure report with numbered fix steps: see [Troubleshooting](#troubleshooting).

## Reviews: how to fill them in

The build stops three times for a review (four when Gate 3 asks for changes: the confirm round). Each stop is the same 7 steps; `status` prints them with the real paths when the run stops:

```bash
# 1. Get the review package the build pushed to your branch
git pull
# 2. Read reviews/<gate folder>/round-<n>/README.md
# 3. In questions.yaml next to it, set every `answer`, then sign_off: approve (true = go on,
#    false = another round), answered_by, answered_on (a quoted "YYYY-MM-DD")
# 4. Check the sheet; repeat 3 and 4 until it says complete
wtw-agentic-de review --gate <gate> --no-git
# 5. Commit and push: the build reads the answers from Git, not from your laptop
git add reviews && git commit -m "Gate <n> answers" && git push
# 6. Check again, now including that the answers are pushed
wtw-agentic-de review --gate <gate>
# 7. Start the next run from the gate and follow it
wtw-agentic-de continue -f
```

| Gate | `--gate` | Folder | The run stops at |
|---|---|---|---|
| Gate 1, design | `design` | `reviews/gate1-design/round-<n>/` | wave `d4` |
| Gate 2, data | `data` | `reviews/gate2-data/round-<n>/` | wave `d8` |
| Gate 3, acceptance (and its confirm round) | `acceptance` | `reviews/gate3-acceptance/round-<n>/` | wave `a2` (confirm round: `a3`) |

**Read first, answer second.** The round's `README.md` holds the evidence; each question's `evidence` field points at its section (for example `README.md#premium-basis`), `context` says it in a sentence, `affects` lists the files or objects the answer changes, and `recommended` is the build's suggestion. Change only `answer` (and `note`, `location`, `add` where they apply) and `sign_off`; leave the other fields as the build wrote them.

**Answer by question type.** `review` checks each rule below and names the question it stops on.

| `type` | Set `answer` to | Also |
|---|---|---|
| `finding` | `accept`, `fix` or `investigate` | A finding to accept or act on (a reconciliation mismatch, a data quality issue, a benchmark answer) |
| `choice` | one of the `options`, copied exactly as written, or `other` | `other` needs a `note` saying what you want |
| `confirm_list` | nothing at the top: set each item's `answer` to `include` or `exclude` | `add:` lists items the build did not propose |
| `data_gap` | `provided`, `not_available`, `later` or `proceed_without` | `provided` needs a `location` (where the data now is) |
| `free_text` | any text | `null` only when the question says `required: false` |

```yaml
- id: claim_basis
  type: choice
  options:
    - claims by date of loss
    - claims by date reported
  recommended: claims by date of loss
  answer: claims by date of loss          # copied from options, or: other
  note: null                              # required with other
- id: source_scope
  type: confirm_list
  items:
    - value: policy_header
      recommended: include
      answer: include
    - value: policy_audit_log
      recommended: exclude
      answer: exclude
  add: []                                 # tables the build did not propose
```

**Changes.** A question can carry a `changes` entry per answer: what the build will change when you pick that answer (`kind`: `metric_view`, `benchmark`, `agent`, `page`, `pipeline` or `none`, and a `description`). An answer with no entry asks for no change. Read the entry before you pick `fix` or an option that asks for a change: that is what the build applies.

**Sign off** at the bottom of the sheet:

```yaml
sign_off:
  approve: true                 # true: go on past the gate; false: another round with these answers
  answered_by: <your name or e-mail>
  answered_on: "2026-12-24"     # quoted
  comment: null                 # say why when approve is false
```

A round with nothing to decide has `questions: []`: only fill in `sign_off`. `approve: false` (with a `comment`) runs the gate's review again with your answers; rounds count against `gates.<gate>.max_rounds` in `project.yaml` (default 3). Every answer goes into `reviews/decisions.yaml` with your name and date.

## The three gates

- [ ] **Step 8. Gate 1, design** (the run stops at wave `d4`; `--gate design`, `reviews/gate1-design/`). Confirm the scope (which source tables and columns), the joins (`erd.html` shows the measured cardinality and orphan rates), the target model and the design decisions (for example how premium or claim counts are defined). Optional: to make the design's expected data quality failures a hard limit on the pipeline wave, copy the totals from the README's "Data quality budget" section into `project.yaml` as `build.pipeline_budget` and run `wtw-agentic-de init` before sub-step 5. Approve: the run goes on at `d4`. Another round, or a change asked for: it reruns from `d3` (session 23 changes the design and writes round `<n+1>`).
- [ ] **Step 9. Gate 2, data** (the run stops at wave `d8`; `--gate data`, `reviews/gate2-data/`). Check the reconciliation of the published tables against your control totals, the rows the pipeline dropped or quarantined and why, and the expectation warnings. A round with nothing to decide has `questions: []`: only fill in `sign_off`. Approve: the run goes on at `d8`. Another round, or a pipeline change asked for: it reruns from `d5` (pipeline, converge, reconcile).
- [ ] **Step 10. Gate 3, acceptance** (the run stops at wave `a2`; `--gate acceptance`, `reviews/gate3-acceptance/`). Check the metric views (measures, dimensions, comments), the Genie Agent, its benchmark scores (tuning and holdout split) and the report simulation (each report question asked as a business user would, graded against its ground truth). Approve with no change asked: the run writes the build summary and ends. A `fix` or another round: `a2` records the requests, `r1` applies them, `r2` redeploys, re-evaluates and writes round `<n+1>` (a short confirm sheet, one finding per request plus one for regressions; the full package again if the benchmark drops more than `gates.acceptance.regression_pp`, default 2 points, or a passing report answer fails). The run stops again for you to answer round `<n+1>` the same 7 steps, then `a3` records it and writes the summary. `wtw-agentic-de confirm-round` checks a confirm sheet has one finding per request.

## Finish

- [ ] **Step 11. Review and merge.** `docs/BUILD_SUMMARY.md` links everything the build deployed, every review round and the entity-relationship diagram, and ends with `## Next steps`: the publish commands below with their values filled in. Review the branch and merge its pull request yourself: the build never pushes to `main`.

After Gate 3 is signed off (both are optional and print what they would do first):

* `wtw-agentic-de publish-lessons`: checks `docs/LESSONS.md` holds no client data (no three-part table names, ids, emails, URLs, SQL or currency amounts) and copies it to the SDK lessons volume, so later builds can learn from this one.
* `wtw-agentic-de publish-pages --dry-run`: shows this build's glossary Pages and its `Decisions: loss_ratio_marine_cargo` Page as `wtw-agentic-de promote` will publish them, only when Gate 3 answered `publish_pages: yes`. Builds publish nothing since 0.1.16: without `--dry-run` it exits 2.

## Promote to prod

- [ ] **Step 12. Promote to prod.** After Gate 3 sign-off and the merge, `promote` deploys the three bundles to the prod workspace as the prod service principal, probes each agent, then writes, links, tags and publishes the Pages. Builds write draft Pages only and tag nothing into a domain; only promote does, on the prod assets. Every command below is a dry run until the last one.
  1. **Fill in the prod values.** `wtw-agentic-de promote` reads `promote/prd.yml` (`init` wrote it with `host`, `service_principal`, `account_id` and `pages.domain_id` empty) and adds a section per bundle with each variable that has no default. It lists every empty value and every key a bundle does not declare, and exits 1 until there are none. A value may be `${env:NAME}`. Commit the file: it holds no secrets.
  2. **Check the prod workspace** (read only): `wtw-agentic-de promote --profile <prod profile>`. The profile's host must equal `host`. It checks the service principal, the domain, the catalogs, the transform and published schemas (promote creates no schema: ask the platform team for them), the warehouses, the SDK wheel in prod and `genie_parent_path`; each failed check names its key in the values file. Then it checks Gate 3, a clean and pushed clone, no `variable-overrides.json` for the target, no bundle that would create a schema, and that you are the service principal, and runs `bundle validate --strict` on each bundle.
  3. **Deploy:** `wtw-agentic-de promote --profile <prod profile> --confirm loss_ratio_marine_cargo`. It stops at the first failed step; rerunning is safe. `--skip pages` deploys without the Pages steps (a redeploy that changes no term); `--page-owner <principal id>` makes that principal the owner of the synced Pages.
  4. **Commit** `docs/deployment/promote_prd.md` (written by every `--confirm` run, also a failed one) and `promote/prd.yml`.

  Promote keeps no record and `destroy` does not remove prod: the report's "Removing this deployment" section lists the steps to remove it by hand (`docs/design/promote.md` section 8). `--as-self` skips the service principal check for a test promote; `--values promote/test.yml` tries it against a test workspace.

## Troubleshooting

| What you see | What to do |
|---|---|
| `init` reports a check that needs action | Fix it in `project.yaml` or the workspace and rerun `init`. `--dry-run` shows what it would write; `--skip-checks` goes on past a check you know is fine |
| `deploy` reports errors from the setup job | Fix what it names and rerun `deploy`; `--check-only` runs only the checks |
| `build` says the SDK skills are missing or old | `wtw-agentic-de install-skills` (`deploy` also installs them) |
| A wave failed | `wtw-agentic-de status` (or `failure`) prints the report: the issue in plain words, the failed check, whether a session marked that check `pass` while the gate failed it (the session missed a rule), the files to read, the edit to make, and numbered steps. Follow them. They usually end with: in your clone `git pull --rebase`, change the file, commit, push, then `wtw-agentic-de continue --from-wave <wave> -f` |
| `review` says the sheet is not complete | It lists each problem: `not answered`; `answer 'other' needs a note`; `is not one of the options` (copy the option text exactly); `no include/exclude answer for ...` (a `confirm_list` item); `answer 'provided' needs a location`; a `sign_off` field not set (`answered_on` must be a quoted date). Fix and rerun with `--no-git` |
| `review` (without `--no-git`) says the answers are not pushed | Commit and push `reviews/`: the build reads the answers from Git |
| `continue` says your clone is not in step with the branch | `git pull --rebase`, push what you have, rerun `continue` |
| Commits the build could not push | Push them from the workspace Git folder first (`status` prints its path): the next run starts by syncing that folder with your branch, and anything not on the branch is lost |
| A file you fixed by hand changed back | `continue --from-wave <wave>` runs that wave's sessions again before its gate; a hand fix stays only if the session's plan keeps it. The failure report says when that matters |
| A gate keeps going round | Rounds count against `gates.<gate>.max_rounds` in `project.yaml` (default 3) |
| Wave `13` stopped on the asymptote gate | The tuning score stopped improving below the target: improve it, or record that the owner accepts it with `wtw-agentic-de accept-tuning --reason "..."` |
| `r2` failed on check `confirm_round` | `wtw-agentic-de confirm-round --write` splits a finding that covers several requests |
| A fix that is not a gate answer | `wtw-agentic-de restart --from-wave <wave>` |
| `promote` exits 1 on the values file | Fill in each key it lists in `promote/prd.yml`; remove keys a bundle does not declare |
| `promote` says the profile's host is not `host` | Use a CLI profile for the prod workspace named in `promote/prd.yml` |
| `promote` skipped a Page "made by hand" | A Page of the same title exists that this project did not write: rename or delete it, then rerun |
| `destroy` exits 2 for `prd` | Prod is removed by hand: follow "Removing this deployment" in `docs/deployment/promote_prd.md` |

**To read a failure yourself**, in the workspace Git folder (`status` prints its path):

* `.build-status/<run id>/wave_<id>_gate.json`: each check with `pass` or `fail` and a `detail` saying what is wrong;
* `.build-status/<run id>/<session>.json`: what the session says it did, with its own checks;
* `docs/sessions/`: the session's summary;
* `docs/plans/waves.json` (the wave's `gate` list: the rule that failed) and `docs/plans/plans/<session>_*.md` (the plan the session followed). When the gate and the plan disagree, the gate is the rule to meet.

## Reference

### How the build works

The build is a Lakeflow job (your own instance of `genie-build-waves`, created by `deploy`). It runs in the workspace, as you, from a hidden workspace Git folder on branch `genie-build-development-v4`; your laptop only starts, follows and resumes it. The job runs **waves** in order. Each wave runs one or more Genie Code **sessions** in parallel, each with a plan (`docs/plans/plans/<nn>_*.md`) and a list of files it may change. After the sessions:

1. **integrate** merges their work, commits it as `wave(<id>): <sessions>` and pushes it to your branch;
2. **gate** (a notebook, no AI) checks the wave's criteria (`docs/plans/waves.json`, the wave's `gate` list) and writes `.build-status/<run id>/wave_<id>_gate.json`;
3. **gate_check** lets the next wave start only if the gate passed; otherwise the run stops there.

Three waves (`d4`, `d8`, `a2`) are **review gates**: the run stops until an owner answers a question sheet in Git. When Gate 3 asks for changes, `a3` stops the same way for the confirm round. Each run starts by syncing the workspace Git folder with your branch, so what you push is what the next run sees.

### The waves in detail

`wtw-agentic-de waves` prints this list from your own `docs/plans/waves.json`. Session numbers match the plan files in `docs/plans/plans/`; each session writes a summary to `docs/sessions/`.

**Data engineering** (on your sources, into your destination catalog)

| Wave | Sessions | What happens | You get |
|---|---|---|---|
| `d0` | 01 | Inputs check: expands the schemas and catalogs in `project.yaml` to tables, checks the build can read them, reads the control files (PDF controls go through `extract-controls`) | Access problems reported before any work |
| `d1` | 02, 03, 20, 21 (parallel) | Domain research (terms, KPIs, regulation, earlier projects' decisions), supplemental files (business rules, KPI formulas), source inventory and scope proposal, profiling of the control totals | `docs/research/`, `docs/context/`, the proposed scope |
| `d2` | 04, 22 (parallel) | Deep profiling of every in-scope table (grain, keys, nulls, cadence) and proofs of every cross-system join with measured cardinality and orphan rates | `docs/data_profiles/`, `joins.json` |
| `d3` | 23 | Target model, transformation rules, data quality budget and the Gate 1 package | `reviews/gate1-design/round-<n>/` |
| `d4` | G1 | **Gate 1.** Stops until signed off, then records the answers in `reviews/decisions.yaml` | |
| `d5` | 24 | Writes the Lakeflow pipeline (transform and published tables, expectations, quarantine) from the design and the Gate 1 answers | `data-pipelines/` |
| `d6` | 25 | Deploys and runs the pipeline in development, reads its events, fixes and reruns until it succeeds within the budget | A clean pipeline update |
| `d7` | 26, 28 (parallel) | Reconciles the published tables against your control totals and writes the Gate 2 package; profiles the published tables for the semantic layer | `docs/reconciliation/results.md`, `reviews/gate2-data/round-<n>/` |
| `d8` | G2 | **Gate 2.** Stops until signed off, then records the answers | |

**Semantic layer** (on the published tables)

| Wave | Sessions | What happens | You get |
|---|---|---|---|
| `2` | 05 | Metric view YAML: measures, dimensions, joins and comments from the profiles and the glossary | `ontology-metric-views/metric_views/` |
| `3` | 06 | Deploys and registers the metric views, smoke-tests each one | Metric views in Unity Catalog |
| `4` | 07, 08 (parallel) | Writes and upserts the glossary Pages (UC Pages); groups the metric views into Genie Agents | Pages, agent definitions |
| `5` | 09 | Deploys the Genie Agents, probes each one, and plans the Page links (`link-domain --dry-run`; promote adds the links and domain tags in prod) | Working Genie Agents |
| `6` | 10a, 10b, 10c (parallel) | Writes benchmark questions with expected SQL for each view group and across views, split into tuning and holdout | `docs/tuning/benchmark/` |
| `7` | 11 | Benchmark baseline and the first tuning plan | `docs/tuning/accuracy_history.json` |
| `8`-`10` | 12, 13, 14 | Three tuning iterations, metric views first (comments, synonyms, measures) before agent instructions | A rising tuning score |
| `11`-`13` | 15, 16, 17 | Up to three more iterations, only until the score stops improving (the asymptote rule; the holdout must stay within one question or 2 points); 17 writes the tuning summary | `tuning_summary.md` |
| `14` | 18 | Report simulation: asks each persona's report questions as a business user would, without reading the tuning files, and grades the answers | `docs/evaluation/report_simulation_results.md` |

**Acceptance**

| Wave | Sessions | What happens | You get |
|---|---|---|---|
| `a1` | 27 | Gate 3 package: metric views, agent, benchmark and report scores, with a `changes` entry for every answer that asks for one | `reviews/gate3-acceptance/round-<n>/` |
| `a2` | G3 | **Gate 3.** Stops until signed off, then records every answer and every requested change (approved or not) | `docs/rework/round-<n>/requests.md` |
| `r1` | 29 | Applies each requested change by kind (metric view, benchmark, agent, page, additive pipeline change) or defers it with a reason; ends with nothing done when nothing was asked | `docs/rework/round-<n>/results.md` |
| `r2` | 30 | Redeploys what changed, reruns the benchmark and the report simulation, compares with round `<n>`, writes round `<n+1>` | The confirm sheet |
| `a3` | G3F | Records the confirm round, writes `docs/BUILD_SUMMARY.md`, the entity-relationship diagram and `docs/LESSONS.md` | The build summary |

Build job tasks are named `w<wave id>_<step>`: `wd6_sessions` runs wave `d6`'s sessions, `w2_gate` checks wave `2`'s gate, `wd4_gate_check` stops the run when a gate is not signed off; `sync` pulls the branch into the workspace Git folder, `integrate` commits and pushes, `build_verdict` fails the run if any gate failed. Each session's summary is in `docs/sessions/` (one line per session, newest first, in `docs/sessions/INDEX.md`).

### What the wave ids mean

| Ids | Part of the build | Gate |
|---|---|---|
| `d0`-`d8` | Data engineering: inputs, discovery, profiling and join proofs, design, pipeline, reconciliation | Gate 1 is recorded in `d4`, Gate 2 in `d8` |
| `2`-`14` | Semantic layer: metric views, UC Pages, Genie Agent, benchmark, tuning, report simulation | |
| `a1`-`a2` | Gate 3 package and record | Gate 3 is recorded in `a2` |
| `r1`-`r2` | Rework: apply the Gate 3 change requests, re-evaluate, write the confirm round | |
| `a3` | Confirm round record and build summary | The Gate 3 confirm round is recorded in `a3` |

## Commands

Every command takes `--help`; most take `--profile`, `--project-dir` and (build commands) `--job-id` to override what `init` and `deploy` stored. Commands that change something (`init`, `accept-tuning`, `destroy`, `promote`) ask before they commit, push or delete, or are dry runs until you confirm. `wtw-agentic-de --version` prints the installed SDK version.

**Set up**

| Command | What it does | When to use it |
|---|---|---|
| `wtw-agentic-de init` | First run: writes `project.yaml` and this playbook. Later runs: checks `project.yaml` and the workspace (sources, warehouse, catalog, SDK wheel, Discover domain, control files), writes the run project (`docs/plans/`, bundles, `sdk_config.json`), commits and pushes, creates the workspace Git folder. `--dry-run` shows what it would write; `--no-push` prints the Git commands instead; `--skip-checks` goes on past a check that needs action | Steps 3 and 5; again after every change to `project.yaml` |
| `wtw-agentic-de deploy` | Deploys your build instance (the job) at the pinned SDK version, runs its setup job, installs the SDK skills. `--check-only` runs only the checks | Step 6; again after upgrading the SDK |
| `wtw-agentic-de install-skills` | Installs the SDK skills as Genie Code user skills (`deploy` does this) | When `build` says the skills are missing or old |

**Run and follow**

| Command | What it does | When to use it |
|---|---|---|
| `wtw-agentic-de build -f` | Starts a new run from the first wave and follows it | Step 7, once |
| `wtw-agentic-de status -f` | Where the latest run is: running waves, a gate waiting for you, or the failure report of a wave that stopped. `-f` keeps following | Any time; after closing the terminal |
| `wtw-agentic-de waves` | Every wave, its sessions, where the gates stop and what each task key means | To find a wave id or a task |
| `wtw-agentic-de review --gate <gate>` | Checks an answer sheet: every answer set and allowed, sign-off complete, and (without `--no-git`) committed and pushed. Prints the next command | Each gate, sub-steps 4 and 6 |
| `wtw-agentic-de continue -f` | Resumes the build after a gate: at the gate wave when approved, at the rework wave when you asked for another round or a change. Checks your clone is in step with the branch first. `--from-wave <wave>` resumes at a wave after you fixed a failure; `--dry-run` shows the tasks | After each gate; after a fix |
| `wtw-agentic-de restart --from-wave <wave>` | Starts a fresh run at that wave and every later one, with the last run's parameters | After a fix that is not a gate answer, when `continue` does not fit |

**When a wave stops**

| Command | What it does | When to use it |
|---|---|---|
| `wtw-agentic-de failure` | The failure report for a run or wave (`--run-id`, `--wave`, `--json`): the kind of problem, the failed checks, the session that disagreed with the gate, the files to read and to change, and numbered fix steps | A wave failed (`status` prints the same report) |
| `wtw-agentic-de confirm-round` | Checks the Gate 3 confirm sheet has one finding per change request plus one for regressions; `--write` splits a finding that covers several requests | `r2` failed on check `confirm_round` |
| `wtw-agentic-de accept-tuning --reason "..."` | Records that the owner accepts a tuning curve that stopped improving below the target (`docs/tuning/owner_acceptance.md`), commits and pushes it | Wave `13` stopped on the asymptote gate |
| `wtw-agentic-de open-requests --gate <gate>` | Lists the gate's change requests without a resolution (exit 0 when none) | To see what `r1` still has to do |

**Glossary, diagram and publishing**

| Command | What it does | When to use it |
|---|---|---|
| `wtw-agentic-de erd` | Redraws the entity-relationship diagram (HTML and Mermaid) from the `joins.json` files | To look at the joins locally |
| `wtw-agentic-de extract-controls` | Reads PDF reconciliation controls into control tables (wave `d0` runs it) | To check a control PDF before the build |
| `wtw-agentic-de link-domain` | Plans the links from the glossary Pages to the metric views and Genie Agents (`docs/pages/domain_links.md`; wave `5` runs it). Since 0.1.16 it is a dry run outside promote: only `promote` adds Page links and domain tags, on the prod assets | To review the planned links after a redeploy |
| `wtw-agentic-de shared-glossary` | Does nothing since 0.1.16 and exits 2: shared glossary terms (`docs/glossary/shared/`) are context for the build sessions only and never published as Pages | Never; kept so older run kits do not fail |
| `wtw-agentic-de check-gate3` | Exit 0 when Gate 3 is signed off, 3 when not | In scripts |
| `wtw-agentic-de publish-lessons` | See Finish | After Gate 3 |
| `wtw-agentic-de publish-pages` | See Finish. `--dry-run` only: a live run exits 2 (promote publishes) | After Gate 3, when `publish_pages` is yes |
| `wtw-agentic-de next-steps` | Prints the publish commands with your values filled in | After the build |

**Prod and clean up**

| Command | What it does | When to use it |
|---|---|---|
| `wtw-agentic-de promote` | Promotes a signed-off UAT build to prod (0.1.16): deploys the bundles, probes the agents, then publishes the Pages (builds write draft Pages only). Reads `promote/<target>.yml` (`--target`, default `prd`; `init` writes it with the fixed keys: `host`, `service_principal`, `account_id`, `pages.domain_id`; an older `pages.shared_domain_id` is reported as no longer used). It adds a section per bundle with each variable that has no default (comment = the variable's description) and never changes a value; a value may be `${env:NAME}`. It lists every empty value and every key the bundle does not declare, and exits 1 until there are none. Commit the file: it holds no secrets. `--values <file>` reads another file, for example `promote/test.yml` to try promote against a test workspace. With a complete file it then reads the target workspace (read only) through `--profile <profile>`: the profile's host must equal `host` (otherwise nothing else is read), and the service principal, the domain, every catalog, the transform and published schemas (promote creates no schema: ask the platform team for them), the metric views' source schema, the warehouses, the SDK wheel folder `<sdk_volume_path>/releases/<sdk_version>/` and `genie_parent_path` must exist. Each failed check names its key in the values file; exit 1 until all pass. Then it checks that Gate 3 is signed off, that you run from a git clone with no uncommitted changes and every commit pushed, that no bundle has a `.databricks/bundle/<target>/variable-overrides.json` (promote passes every value), that no bundle would create a schema in the target (keep the pipeline's `schemas` resource under `targets.dev.resources`; a build made before 0.1.16 moves `data-pipelines/resources/published.schema.yml` there), and that you are the `service_principal`. Without `--confirm` it is a dry run: it lists the steps and runs `bundle validate --strict` on each bundle (the agents are rendered first), deploys nothing, and prints the deploy command. `--confirm <project>` (the project name) deploys in order: the pipeline (deploy, then run it), the metric views (deploy, then run `register_metric_views`), the agents (render with `--check`, deploy, then ask each agent its first sample question: it must answer with a query that succeeds). Then the Pages steps: it deletes the Page links older builds recorded in `docs/pages/asset_links.json` (they point at dev assets), writes the project's term Pages and its `Decisions:` Page from the promoted commit as drafts in `pages.domain_id` (a Page of the same title made by hand is skipped and listed: rename or delete it, then rerun), links each Page to the prod metric views, agents and sources, tags the metric view schema, the published schema and each agent into the domain, and publishes the Pages only after every link was made. `--page-owner <principal id>` (the decimal id of a user, group or service principal) makes that principal the owner of every synced Page; without it the service principal stays the owner. `--skip pages` deploys without the Pages steps (for a redeploy that changes no term). It stops at the first failed step (rerunning is safe). Promote keeps no record: nothing goes into `docs/resources/created.json`, and `destroy` does not remove prod. Every `--confirm` run, also a failed one, writes `docs/deployment/promote_<target>.md`: the commit, identity, each step's result, each agent's probe, the Pages, link ids and tags, and a "Removing this deployment" section with the steps to remove prod by hand. Commit both files. `--as-self` skips the service principal check, for a test promote (what you deploy is owned by you). See `docs/design/promote.md` | Step 12: after Gate 3 sign-off, fill in the prod values, run the dry run, then deploy with `--confirm` |
| `wtw-agentic-de destroy` | Removes dev and UAT builds only: for a promote target (`prd`, `prod`, or any target with a `promote/<target>.yml`) it exits 2 and points at `docs/deployment/promote_<target>.md`, because promote keeps no record (remove prod by hand, `docs/design/promote.md` section 8). Deletes what this build recorded as created in `docs/resources/created.json`, in dependency order: Page links, the Genie Agents, metric views and pipeline bundles, tables, schemas (only when empty), project Pages, then the build instance. Shared-domain Pages are never deleted. Prints the plan (each object with its workspace identity) and, in a terminal, asks for the project name before deleting; otherwise it writes the plan to `docs/resources/destroy_report.md` and stops. With no record, or when the project files name objects the record does not hold, it finds them from the project files and the workspace (including the pipeline's transform schema, its datasets made by this project's pipeline, and the PDF control tables from `docs/plans/de_sources.json`), and approving records them. `--only <kind|id>` / `--exclude <kind|id>` (repeatable) limit the plan; `--yes` approves without the prompt and needs `--confirm <project>` for non-dev targets or when the plan records new objects; refuses while a build run is active. Runs from a git checkout: for each bundle it passes the variables and writes a temporary stub for the git-ignored rendered agent file, and the plan shows them; if a bundle still cannot load it stops before deleting and names the file to copy. The decisions Page and lessons, the workspace Git folder and the SDK skills go only with `--include-precedents`, `--include-git-folder`, `--include-skills`. `--discover` only writes the candidates as `created: unknown` | When the project is finished or abandoned |
| `wtw-agentic-de record-resource` | Adds an object to `docs/resources/created.json` (the record `destroy` reads) by hand | When you created something for the build yourself |
