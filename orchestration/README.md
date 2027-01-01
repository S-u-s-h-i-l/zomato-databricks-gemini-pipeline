# Pipeline Orchestration — Databricks Workflows

This project uses **Databricks Workflows** (`Jobs & Pipelines`) to orchestrate the Zomato Medallion pipeline natively on **Databricks Free Edition** — zero local Docker infrastructure required.

## Workflow: `zomato_medallion_job`

```text
load_bronze_tables (SQL Task)
        │
        ▼
verify_bronze_row_counts (SQL Task)
        │
        ▼
(Day 6/7) gemini_enrichment / text_to_sql
```

*(Optionally, you can also add a **dbt** task in Databricks Workflows pointing to this Git repo to run `dbt run` and `dbt test` natively as part of the same job.)*

## How It Was Built
- Created through the **Databricks UI** (`Jobs & Pipelines → Create → Job`) — full step-by-step instructions live in [`docs/day-05-orchestration.md`](../docs/day-05-orchestration.md).
- If you prefer **job-as-code**, the sanitized exported JSON is available right here in [`zomato_medallion_job.json`](zomato_medallion_job.json) *(replace `<YOUR_...>` placeholders with your own Databricks IDs and email)*.

## Why Databricks Workflows (vs. Airflow in Docker)?
- **Zero local overhead:** Runs completely on Serverless compute in the cloud (no Docker Desktop or local RAM consumption).
- **100% Databricks-native:** Lives next to Unity Catalog tables, SQL Editor queries, and Serverless Starter Warehouse.
- **Built-in production features:** Task dependencies, retries, schedules/table triggers, run history, execution durations, and visual DAG graph out of the box.
