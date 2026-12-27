# Day 2 — Load Raw CSV Files into Bronze Delta Tables

**Goal:** Ingest all 7 staged CSV files from `/Volumes/zomato/bronze/raw_data/` into **Delta Lake** tables inside `zomato.bronze`.

---

## Why Use `read_files()` + Ingestion Metadata?

- **Direct Volume-to-Delta ingestion:** `read_files()` works natively on Databricks Serverless SQL Warehouses without configuring external cloud stages or IAM roles.
- **`mode => 'PERMISSIVE'`:** Prevents a single malformed row in a large CSV (like the 1.24 GB `orders.csv`) from failing the entire load.
- **Lineage columns:** Adding `_source_file` (`_metadata.file_path`) and `_ingested_at` (`current_timestamp()`) lets you trace every row back to its exact source file and load time.

---

## Steps

1. Open Databricks **SQL Editor**.
2. Open and run [`databricks/02_load_bronze_tables.sql`](../databricks/02_load_bronze_tables.sql).
   - Tip: Smaller tables (`food`, `menu`, `restaurant`, `users`, `reviews`) load in seconds. `order_items` (910.87 MB) and `orders` (1.24 GB) take slightly longer.
3. Run the verification query at the bottom of the script to inspect `SHOW TABLES IN zomato.bronze;` and compare row counts across all 7 tables.
4. Save a screenshot of your table list and row counts in `docs/` for your README and LinkedIn update.

---

## Challenge Hit: `DELTA_INVALID_CHARACTERS_IN_COLUMN_NAMES`

While loading `users.csv` into `zomato.bronze.users`, Databricks threw this error:

![DELTA_INVALID_CHARACTERS_IN_COLUMN_NAMES error on zomato.bronze.users](images/day-02-delta-column-error.png)

```text
[DELTA_INVALID_CHARACTERS_IN_COLUMN_NAMES] Found invalid character(s) among ' ,;{}()\n\t='
Invalid column names: Marital Status, Monthly Income, Educational Qualifications, Family size.
```

### Why This Happened
Unlike CSV files or Snowflake (which accept spaces in quoted identifiers easily), **Delta Lake forbids spaces and certain special characters (` ,;{}()\n\t=`) in column names by default** to guarantee compatibility with Parquet and downstream analytics engines.

### Two Ways to Fix It

1. **Option A — Enable Delta Column Mapping (used in Bronze ✅):**
   Keep raw source column names untouched in Bronze by adding:
   ```sql
   CREATE OR REPLACE TABLE zomato.bronze.users
   TBLPROPERTIES ('delta.columnMapping.mode' = 'name') AS
   SELECT
     *,
     _metadata.file_path AS _source_file,
     current_timestamp() AS _ingested_at
   FROM read_files(
     '/Volumes/zomato/bronze/raw_data/users.csv',
     format => 'csv',
     header => true,
     inferSchema => true,
     mode => 'PERMISSIVE'
   );
   ```
   - **Why this is best practice for Bronze:** The Bronze layer should stay as close to the raw source file as possible. We'll standardize column names into clean `snake_case` (`marital_status`, `monthly_income`, `educational_qualifications`, `family_size`) in **Day 3 (`dbt` Silver staging)**.

2. **Option B — Rename columns inline during `SELECT`:**
   Explicitly alias every spaced column inside the Bronze query (e.g., `` `Marital Status` AS marital_status ``). This works too, but couples schema renaming logic to the raw ingestion script.

---

## Verification Results

All 7 Bronze Delta tables loaded successfully — **35,098,291 total rows** (queried in `1.43s` on the Serverless Starter Warehouse!):

![Verified Bronze Delta table row counts in Databricks SQL Editor](images/day-02-bronze-row-counts.png)

| Bronze Delta Table | Row Count |
| :--- | ---: |
| `zomato.bronze.order_items` | 22,998,179 |
| `zomato.bronze.orders` | 10,000,000 |
| `zomato.bronze.menu` | 1,179,936 |
| `zomato.bronze.food` | 371,632 |
| `zomato.bronze.reviews` | 300,000 |
| `zomato.bronze.restaurant` | 148,544 |
| `zomato.bronze.users` | 100,000 |
| **Total** | **35,098,291** |

---

## Verification Checklist

- [x] All 7 Delta tables exist under `zomato.bronze`
- [x] Row counts look reasonable (no empty tables — ~35M+ total rows!)
- [x] `users.csv` column-name error resolved with Delta Column Mapping
- [ ] Changes committed & pushed to GitHub
