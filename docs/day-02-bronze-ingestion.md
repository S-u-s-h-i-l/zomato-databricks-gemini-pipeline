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

## Verification Checklist

- [ ] All 7 Delta tables exist under `zomato.bronze`
- [ ] Row counts look reasonable (no empty tables)
- [ ] `_source_file` and `_ingested_at` columns are populated
- [ ] Changes committed & pushed to GitHub
