# Zomato AI Data Engineering Pipeline (Databricks + dbt + Gemini)

An end-to-end **Data Engineering & AI** project re-architecting the Zomato analytics pipeline on **Databricks Free Edition**, **Delta Lake**, **Unity Catalog**, **`dbt-databricks`**, and the **Google Gemini API** — built completely on free tiers.

> Inspired by Darshil Parmar's _Zomato AI Data Analytics_ reference architecture (originally Snowflake + OpenAI), re-engineered from scratch on Databricks + Gemini.
>
> 📖 **Step-by-step guide:** See [`docs/index.md`](docs/index.md) (structured for GitHub Pages!).

---

## Architecture

![Zomato AI Data Engineering Pipeline Architecture (Databricks + dbt + Gemini)](docs/images/architecture-diagram.jpg)

```text
Raw Dataset (CSV/JSON)
        │
        ▼
Unity Catalog Volume (zomato.bronze.raw_data)
        │
        ▼
Bronze Layer (Delta Lake Raw Tables)
        │
        ▼
dbt-databricks (Silver Staging → Gold Facts, Dimensions & Marts + Tests & Lineage)
        │
        ├──► AI Layer 1: Gemini LLM Review Enrichment (sentiment, tags, summaries → Delta)
        ├──► AI Layer 2: Gemini RAG Chatbot (chat with customer reviews)
        └──► AI Layer 3: Gemini Text-to-SQL (natural language → Databricks SQL on Gold marts)
```

---

## Tech Stack

- **Lakehouse Platform:** Databricks Free Edition (Serverless SQL Warehouse, Unity Catalog, Delta Lake)
- **Transformations & Data Quality:** `dbt-databricks` (Medallion Architecture, tests, docs, lineage)
- **Orchestration:** Databricks Workflows (`Jobs & Pipelines`)
- **AI / LLM Layer:** Google Gemini API (`google-genai` SDK)
- **Language & Tooling:** Python 3.10+, SQL, VS Code, Git & GitHub

---

## Local Setup (VS Code)

1. **Clone this repository** and open it in VS Code.
2. **Create and activate a virtual environment:**
   ```bash
   python -m venv .venv
   .venv\Scripts\activate
   ```
3. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```
4. **Configure environment variables:**
   - Copy `.env.example` to `.env`
   - Fill in your Databricks Free Edition Hostname, SQL Warehouse HTTP Path, PAT, and Google AI Studio `GEMINI_API_KEY`.
   - Never commit `.env` or `profiles.yml`.

---

## Project Structure

```text
zomato-databricks-gemini-pipeline/
├── data/                   # Local raw dataset files (gitignored)
├── databricks/
│   ├── 01_unity_catalog_setup.sql
│   ├── 02_load_bronze_tables.sql
│   └── 03_inspect_bronze_schemas.sql
├── ingestion/              # Python/PySpark ingestion scripts
├── dbt_zomato/
│   ├── dbt_project.yml     # dbt project config (silver views, gold Delta tables)
│   ├── profiles.yml.example# Placeholder connection template
│   ├── macros/             # generate_schema_name.sql
│   └── models/
│       └── staging/        # _sources.yml + 7 Silver stg_*.sql views
├── orchestration/          # Airflow DAGs or Databricks Workflow configs
├── ai_layer/
│   ├── enrichment/         # AI Layer 1: Gemini structured review enrichment
│   ├── rag_chatbot/        # AI Layer 2: RAG chatbot over reviews
│   └── text_to_sql/        # AI Layer 3: Text-to-SQL against Databricks Gold layer
├── docs/                   # Step-by-step guide (GitHub Pages ready) & screenshots
├── .env.example
├── .gitignore
├── requirements.txt
└── README.md
```

---

## Dataset

All 7 raw CSV files (~2.3 GB total) are staged inside the Unity Catalog Volume `/Volumes/zomato/bronze/raw_data`:

| File              | Size      | Bronze Delta Table          | Verified Rows |
| :---------------- | :-------- | :-------------------------- | ------------: |
| `food.csv`        | 16.41 MB  | `zomato.bronze.food`        |       371,632 |
| `menu.csv`        | 62.78 MB  | `zomato.bronze.menu`        |     1,179,936 |
| `order_items.csv` | 910.87 MB | `zomato.bronze.order_items` |    22,998,179 |
| `orders.csv`      | 1.24 GB   | `zomato.bronze.orders`      |    10,000,000 |
| `restaurant.csv`  | 44.57 MB  | `zomato.bronze.restaurant`  |       148,544 |
| `reviews.csv`     | 24.23 MB  | `zomato.bronze.reviews`     |       300,000 |
| `users.csv`       | 10.72 MB  | `zomato.bronze.users`       |       100,000 |
| **Total**         | **~2.3 GB** | **7 Bronze Delta tables** | **35,098,291** |

---

## Build Progress (7-Day Plan)

- [x] Day 1: Project scaffold & Unity Catalog setup SQL
- [x] Day 1: Upload raw dataset to Unity Catalog Volume + Day 1 commit
- [x] Day 2: Load raw files into Bronze Delta tables (35,098,291 rows verified!)
- [x] Day 3: Initialize `dbt-databricks` & build Silver staging models (`PASS=7 ERROR=0` in `20.86s`)
- [x] Day 4: Build Gold marts (7 Delta tables), add `dbt` tests (fixed `food.csv` + `dim_menu` grain → 22/22 PASS) & lineage docs
- [x] Day 5: Pipeline orchestration (Databricks Workflows — `zomato_medallion_job` green in `1m 54s`)
- [ ] Day 6: Gemini Review Enrichment & RAG Chatbot
- [ ] Day 7: Gemini Text-to-SQL, README polish & demo

---

## Challenges & Lessons Learned

### Day 4 — `dbt test` Caught 131,361 Non-Unique `menu_id`s in `dim_menu`
- **Problem:** Adding `dim_menu` triggered `unique_dim_menu_menu_id` failures on 131,361 `menu_id` values. Inspecting the data proved `menu_id` wasn't the primary key — each `menu_id` mapped to **multiple distinct `food_id`s** within the same restaurant.
- **Fix:** Avoided blindly deduplicating (which would have silently dropped 131K valid items!). Instead, kept all 1,179,936 rows and created a deterministic surrogate key `MD5(CONCAT_WS('|', menu_id, CAST(restaurant_id AS STRING), food_id)) AS menu_entry_key`. All **22/22 Gold tests PASS**.

---

### Day 4 — `dbt test` Caught 71 Malformed CSV Rows in `food.csv`
- **Problem:** Running `dbt test` on the Gold layer passed 16/17 tests, but `unique_dim_food_food_id` failed with 2 duplicate keys. Inspecting them revealed **71 shifted raw CSV rows** where `'Veg'` (39 rows) and `'Non-veg'` (32 rows) landed inside `food_id` with `NULL` item names.
- **Fix:** Added `AND item IS NOT NULL` in `stg_food.sql` to filter out the malformed rows cleanly in Silver before promoting to `gold.dim_food`, preventing join fan-out and garbage keys in dashboards/Text-to-SQL.
- **Full write-up:** See [`docs/day-04-dbt-gold.md`](docs/day-04-dbt-gold.md).

---

### Day 2 — `DELTA_INVALID_CHARACTERS_IN_COLUMN_NAMES` on `users.csv`
- **Problem:** Loading `users.csv` into Delta Lake failed because 4 raw CSV headers contained spaces (`Marital Status`, `Monthly Income`, `Educational Qualifications`, `Family size`). Unlike Snowflake, Delta Lake blocks spaces and special characters in column names by default.
- **Fix:** Enabled **Delta Column Mapping** (`TBLPROPERTIES ('delta.columnMapping.mode' = 'name')`) on `zomato.bronze.users` to keep the Bronze layer faithfully raw. Standardized `snake_case` renaming will happen cleanly inside **Silver (`dbt-databricks`)** models on Day 3.
- **Full write-up & screenshot:** See [`docs/day-02-bronze-ingestion.md`](docs/day-02-bronze-ingestion.md).
