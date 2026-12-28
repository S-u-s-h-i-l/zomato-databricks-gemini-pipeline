# Day 3 — `dbt-databricks` Setup & Silver Staging Layer

**Goal:** Connect `dbt-databricks` locally from VS Code to Databricks Free Edition, understand how `dbt` works, inspect the exact Bronze schemas, and build 7 clean **Silver staging views** (`stg_*`).

---

## What `dbt` Does (in 1 Sentence)

**`dbt` turns plain SQL `SELECT` queries into real views and Delta tables inside Databricks** — automatically handling execution order, schema routing, data-quality tests, documentation, and lineage graphs.

---

## Key Files Inside `dbt_zomato/`

| File | Role |
| :--- | :--- |
| `~/.dbt/profiles.yml` *(local only)* | Connection credentials (`host`, `http_path`, `token`). Kept outside Git so secrets never leak. |
| `dbt_zomato/profiles.yml.example` | Safe placeholder template committed to GitHub. |
| `dbt_zomato/dbt_project.yml` | Main project control panel (name, profile link, folder paths, schema & materialization rules). |
| `dbt_zomato/macros/generate_schema_name.sql` | Overrides dbt's default schema naming so models write cleanly to `zomato.silver` and `zomato.gold` (instead of `silver_silver` / `silver_gold`). |
| `dbt_zomato/models/staging/_sources.yml` | Declares all 7 existing `zomato.bronze.*` Delta tables as `dbt` sources so models can use `{{ source('bronze', '...') }}` and build automatic lineage. |
| `dbt_zomato/models/staging/stg_*.sql` | Plain `SELECT` queries (no `CREATE VIEW` needed!) that dbt wraps and builds as views inside `zomato.silver`. |

### `dbt_project.yml` Line-by-Line

- **`name` / `version` / `config-version`**: Project metadata and modern YAML format flag.
- **`profile: 'dbt_zomato'`**: Must match the top key inside `~/.dbt/profiles.yml` so dbt knows which Databricks login to use.
- **`model-paths`, `macro-paths`, `test-paths`, etc.**: Tell dbt where each type of file lives.
- **`clean-targets`**: Folders (`target/`, `dbt_packages/`) removed by `dbt clean` (both are gitignored).
- **`+schema` / `+materialized`** *(the `+` means "apply this config to every file in the folder")*:
  - `staging` → `+schema: silver`, `+materialized: view` (lightweight SQL views, zero duplicate storage)
  - `marts` *(Day 4)* → `+schema: gold`, `+materialized: table` (physical Delta tables, fast for BI & AI)

---

## 1. Configure `profiles.yml` (Local Only — Never Commit!)

```bash
mkdir -p ~/.dbt
cp dbt_zomato/profiles.yml.example ~/.dbt/profiles.yml
```

Fill in `host`, `http_path`, and `token` using the same values from your local `.env`.

## 2. Test the Live Connection

```bash
cd dbt_zomato
dbt debug
```

Confirm there are no errors (`All checks passed!`).

## 3. Inspect Bronze Table Schemas

Run [`databricks/03_inspect_bronze_schemas.sql`](../databricks/03_inspect_bronze_schemas.sql) in Databricks SQL Editor to inspect all columns and inferred types across all 7 Bronze tables in one query via `zomato.information_schema.columns`.

### Key Schema Issues Caught Early
- **`users`**: Contains mixed-case and spaced headers (`Marital Status`, `Monthly Income`, `Educational Qualifications`, `Family size`) plus a `password` column.
- **`menu.price` & `restaurant.cost`**: Inferred as `STRING` (can contain currency symbols or non-numeric values).
- **`restaurant.rating`**: Inferred as `STRING` (can contain non-numeric placeholders like `'--'`).
- **Foreign key naming**: `r_id` / `f_id` in some tables vs `id` in `restaurant` and `restaurant_id` in `reviews`.

## 4. Silver Staging Models (`dbt_zomato/models/staging/`)

All 7 staging models standardize join keys (`restaurant_id`, `food_id`, `user_id`, `order_id`), trim text columns, drop `_rescued_data`, and keep `_source_file` + `_ingested_at` for lineage:

| Model | Key Transformations |
| :--- | :--- |
| `stg_food.sql` | Renames `f_id` → `food_id`, `item` → `food_item`, trims strings. |
| `stg_menu.sql` | Renames `r_id` → `restaurant_id`, `f_id` → `food_id`; safely parses string `price` via `TRY_CAST(REGEXP_REPLACE(...))`. |
| `stg_restaurant.sql` | Renames `id` → `restaurant_id`, `name` → `restaurant_name`; safely parses `rating` and `cost` via `TRY_CAST`. |
| `stg_users.sql` | Renames spaced/mixed-case headers to `snake_case`; **drops `password`** so credentials never flow downstream into analytics or AI prompts. |
| `stg_reviews.sql` | Trims `comment` and preserves clean review text for Day 6 Gemini enrichment & RAG. |
| `stg_order_items.sql` | Standardizes `restaurant_id` and `food_id` across 22,998,179 rows. |
| `stg_orders.sql` | Standardizes `restaurant_id` and trims categorical columns across 10,000,000 rows. |

Run all models:

```bash
dbt run
```

---

## Run Result

`dbt run` built all 7 Silver staging views cleanly on the first pass into `zomato.silver`:

```text
Finished running 7 view models in 0 hours 0 minutes and 20.86 seconds (20.86s).
Completed successfully
Done. PASS=7 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=7
```

*(Schema macro `generate_schema_name.sql` confirmed working — views landed directly in `silver.stg_*`, not `silver_silver.stg_*`.)*

![Verified zomato.silver schema in Databricks showing snake_case stg_users with password excluded](images/day-03-silver-schema.png)

*(Verified via `zomato.information_schema.columns`: 75 clean columns across all 7 Silver views — `stg_users` now uses `snake_case` with `password` excluded and lineage metadata preserved.)*

---

## Day 3 Checklist

- [x] `~/.dbt/profiles.yml` configured (outside Git)
- [x] `dbt debug` passed with zero errors
- [x] Bronze schemas inspected (`03_inspect_bronze_schemas.sql`)
- [x] `dbt_project.yml`, `_sources.yml`, `generate_schema_name.sql`, and all 7 `stg_*` models created
- [x] `dbt run` executed successfully (`PASS=7 WARN=0 ERROR=0` in `20.86s`)
- [ ] Committed & pushed to GitHub
