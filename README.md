# orders-ingestion

An example **ingestion leaf repo** that exercises the **extra DAG parameters** the shared
builder supports — on top of the minimal ingestion contract. It holds only what the
developer writes (`flow.json`, `transform.sql`, `check.sql`); **no Python**. Its whole
CI/CD is inherited from [qguyot-data-cicd](https://github.com/mithy45/qguyot-data-cicd),
and the DAG is generated from the shared library
[qguyot-airflow-dag-builders](https://github.com/mithy45/qguyot-airflow-dag-builders).

Companion to the write-up:
**[Industrializing Airflow](https://mithy45.github.io/qguyot-personal-site/blog/industrializing-airflow-dag-builders/)**.

## The extra DAG parameters

Beyond the ingestion block, this flow tunes how the generated DAG behaves — all handled by
the library, none written as Python:

```json
{
  "name": "orders_daily_ingest",
  "tags": ["sales", "critical"],
  "input_assets": ["customers_daily_ingest"],
  "resources": {
    "pool": "heavy_pool",
    "priority_weight": 20,
    "weight_rule": "absolute",
    "queue": "heavy",
    "max_active_tasks": 4,
    "max_active_runs": 1
  },
  "ingestion": { "...": "..." }
}
```

- **`max_active_tasks` / `max_active_runs`** — DAG-level concurrency caps (at most 4 tasks
  at once, one run at a time — no overlapping backfill days).
- **`resources`** (`pool`, `priority_weight`, `weight_rule`, `queue`) — applied to **every**
  task via the DAG's `default_args`, so this heavier flow is boxed into its own pool and
  jumps the queue under contention without any per-task edit.
- **`input_assets`** — the upstream Assets it consumes: the flow is scheduled **data-aware**
  (runs when `customers_daily_ingest` refreshes) and they land as `inlets` on `start`.
- **`tags`** — surfaced on the DAG in the Airflow UI.

Everything a flow leaves out keeps Airflow's default. See the full list of knobs in the
library's `DagConfig`.

## What the developer writes

- **`flow.json`** — the contract above (DAG params + the `ingestion` block: `bucket`,
  `glob`, `file_format`, a `target: { project, dataset, table }` for `load_raw`'s own
  destination, and a separate `sql_params: { target, source }` injected as-is into the SQL
  tasks — `source.table` carries the raw staging's wildcard pattern (`orders_raw_*`)
  exactly as this flow wants it read; nothing is derived by the platform). flow.json is
  itself a Jinja template, so every `project` above references `{{ env }}` (always `"dev"`
  for now).
- **`transform.sql`** — the `INSERT INTO` the SQL target reading the SQL source
  (`{{ params.target.* }}` / `{{ params.source.* }}`, straight from `sql_params`).
- **`check.sql`** — the quality check (present because `enable_check` is set).

## CI/CD

```yaml
# .github/workflows/pipeline.yml — the whole CI/CD of this repo
jobs:
  run:
    uses: mithy45/qguyot-data-cicd/.github/workflows/ingestion.yml@main
    secrets: inherit
```

The central pipeline validates the config (by requesting the dag-builders repo), runs the
tests, generates `orders_daily_ingest_ingestion.py` from the platform template, and deploys
the flow folder to Cloud Composer.

> Example configuration + queries, written from scratch to illustrate the approach.
