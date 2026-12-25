# Session 24: Author the Transform & Published Pipeline

## Scope
Write the Lakeflow Spark Declarative Pipeline bundle in `data-pipelines/` that builds every table in `docs/design/pipeline_design.md`, as signed off at Gate 1. Do not deploy or run it (session 25 does).

## Context
* Inputs: `docs/design/pipeline_design.md`, `reviews/decisions.yaml` (Gate 1 answers: table scope, definitions, data gaps), `docs/plans/de_sources.json` (destination catalog and resolved schemas, source tables).
* One pipeline, resource key `de_pipeline`, `name: loss_ratio_marine_cargo_pipeline` (the manifest's runtime target looks it up by this name, with the development-mode prefix), in the default publishing mode: transform tables use the fully qualified name in the destination transform schema, published tables in the published schema. Pass catalog and schema names as bundle variables, never hard-coded, so production uses its own.
* Sources are already Delta tables: read them as tables (batch or streaming reads), no Auto Loader or ingestion.
* Expectations: one per rule in the design, with the design's action (`expect`, `expect_or_drop`, `expect_or_fail`). Quarantine tables hold the rows a rule rejects, with the rule name.
* Development target: `mode: development`, serverless, triggered.
* Schemas: the transform schema is never a bundle resource (it already exists). Declare the published schema as a `schemas` resource (key `published_schema`, `catalog_name: ${var.catalog}`, `name: ${var.published_schema}`) under the build targets' resources only (`targets.dev.resources`, and `targets.uat.resources` when the bundle has a `uat` target), never top level or in `prd`: in prod the platform team's schema must already exist, and `wtw-agentic-de promote` refuses a bundle that would create a schema in its target (`docs/design/promote.md`, section 3, Schemas).

## Tasks
1. Create `data-pipelines/databricks.yml` (bundle, variables `catalog`, `transform_schema`, `published_schema`, targets) and the pipeline resource.
2. Write the transformations (SQL or Python, one file per table or layer) with their expectations and quarantine tables.
3. Run `databricks bundle validate --strict --target dev` in `data-pipelines/` and fix every error.
4. Write `data-pipelines/README.md`: tables per layer, expectations, and how each Gate 1 answer is implemented. Add a section `## Change requests`: every `requested` Gate 1 or Gate 2 entry of kind `pipeline` in `reviews/decisions.yaml` (`wtw-agentic-de open-requests --kind pipeline` lists the open ones; include resolved ones too), with its id and where it is implemented. A Gate 2 request reaches this session when `continue` resumed at `d5` (Gate 2 not approved, or approved with answers that ask for a change); implement it here.

## Acceptance Criteria
- [ ] Every table in `pipeline_design.md` is defined, in its designed schema.
- [ ] Every rule in the design has an expectation with the designed action.
- [ ] Every Gate 1 answer in `reviews/decisions.yaml` is implemented and named in the README.
- [ ] Every `requested` pipeline entry (Gate 1 or Gate 2) is implemented and named in the README's `## Change requests`.
- [ ] The only `schemas` resource is `published_schema`, under the build targets (`dev`, `uat`), not top level or in `prd`.
- [ ] `bundle validate --strict` passes.

## Owned Paths
- `data-pipelines/**`

## Dependencies
- Session G1: Gate 1 recorded in `reviews/decisions.yaml`.
