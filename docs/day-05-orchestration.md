# Day 5 — Pipeline Orchestration (Databricks Workflows)

**Goal:** Automate the Zomato pipeline natively inside **Databricks Free Edition (`Jobs & Pipelines`)** so tasks run in the right order with retries, run history, and a visual DAG graph — instead of clicking "Run" manually.

---

## Why I Chose Databricks Workflows (Advantages Over Airflow in Docker)

Initially I considered running Apache Airflow locally in Docker, then switched to **Databricks Workflows** (`Jobs & Pipelines`). Here's why:

- **Zero local overhead:** No Docker Desktop, container builds, or heavy local RAM usage on Windows.
- **100% cloud-native & free:** Runs directly on Databricks Free Edition Serverless compute right next to Unity Catalog tables and SQL Editor queries.
- **Built-in production features:** Task dependencies (`depends_on`), automatic retries, scheduling/table-update triggers, run history, execution durations, and visual DAG tracking out of the box.
- **Cleaner architecture:** Fewer moving parts for a Databricks-first pipeline — everything lives in one platform.

> **How I built this:** I created `zomato_medallion_job` directly through the **Databricks UI** (step-by-step below). If you prefer the **job-as-code JSON**, see [`orchestration/zomato_medallion_job.json`](../orchestration/zomato_medallion_job.json) (replace the `<PLACEHOLDER>` values with your own warehouse ID, query IDs, and email).

*(Note: Airflow is still a great option when orchestrating many external non-Databricks systems together.)*

---

## Step-by-Step Setup in Databricks Free Edition

### 1. Open Jobs & Pipelines
1. In the left sidebar, click **Jobs & Pipelines**.
2. Click **Create → Job**.
3. Rename the job (top-left): **`zomato_medallion_job`**.

### 2. Add Task 1 — Load Bronze Tables
- **Task name:** `load_bronze_tables`
- **Type:** `SQL`
- **SQL task:** `File` (or `Query`) → select your saved **`load_bronze_tables`** query
- **SQL Warehouse:** `Serverless Starter Warehouse`
- Click **Create task**.

*(Optional good practice: under **Retries**, set `1` retry so transient hiccups self-heal.)*

### 3. Add Task 2 — Verify Bronze Row Counts
- Click **+ Add task** → **SQL**.
- **Task name:** `verify_bronze_row_counts`
- **Type:** `SQL`
- **SQL task:** `Query` → select your saved **`bronze_table_load_check`** query
- **SQL Warehouse:** `Serverless Starter Warehouse`
- **Depends on:** `load_bronze_tables` ✅
- Click **Create task**.

### 4. *(Optional Bonus)* Add a `dbt` Task
If you link this GitHub repo to Databricks **Jobs & Pipelines**, you can add a **dbt** task (`Type: dbt`) depending on `verify_bronze_row_counts` to run:
- `dbt run`
- `dbt test`

### 5. Run the Job!
1. Click **Run now** (top-right).
2. Watch both tasks turn **green** in the **Runs** view (`load_bronze_tables` → `verify_bronze_row_counts`).
3. Grab a screenshot of the green DAG run and save it as `docs/images/day-05-databricks-workflow.png`!

### 6. *(Optional)* Export Job JSON
Click the `⋮` menu (top-right) → **View as code (JSON)** if you want to save the workflow definition inside `orchestration/` for reproducibility.

---

## Verified Run Result

`zomato_medallion_job` ran both tasks cleanly end-to-end (**reloading all 35,098,291 rows + verifying row counts in `1m 54s`** on Serverless Starter Warehouse):

![Green Databricks Workflow run for zomato_medallion_job finishing in 1m 54s](images/day-05-databricks-workflow.png)

*(Sanitized job definition exported to [`orchestration/zomato_medallion_job.json`](../orchestration/zomato_medallion_job.json) with personal email and workspace-specific IDs replaced by placeholders.)*

---

## Day 5 Checklist

- [x] Switched Day 5 cleanly to **Databricks Workflows** (removed unused Airflow Docker files)
- [x] Created `zomato_medallion_job` in Databricks **Jobs & Pipelines**
- [x] Ran `zomato_medallion_job` and verified all tasks green (`1m 54s`!)
- [x] Saved green workflow run screenshot to `docs/images/day-05-databricks-workflow.png`
- [x] Exported sanitized job JSON to `orchestration/zomato_medallion_job.json`
- [ ] Committed & pushed to GitHub
