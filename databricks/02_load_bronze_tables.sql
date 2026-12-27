-- ============================================================================
-- Day 2: Load Raw CSV Files from Unity Catalog Volume -> Bronze Delta Tables
-- Platform: Databricks Free Edition (Serverless SQL Warehouse)
-- ============================================================================
-- Loads all 7 Zomato CSV files (~2.3 GB total) from:
--   /Volumes/zomato/bronze/raw_data/
-- into Delta Lake tables inside zomato.bronze with ingestion metadata.
--
-- Tip: Run `orders` and `order_items` last if you want quick feedback first
--      (they are 1.24 GB and 910.87 MB respectively).
-- ============================================================================

USE CATALOG zomato;
USE SCHEMA bronze;

-- 1. Food catalog (16.41 MB)
CREATE OR REPLACE TABLE zomato.bronze.food AS
SELECT
  *,
  _metadata.file_path AS _source_file,
  current_timestamp() AS _ingested_at
FROM read_files(
  '/Volumes/zomato/bronze/raw_data/food.csv',
  format => 'csv',
  header => true,
  inferSchema => true,
  mode => 'PERMISSIVE'
);

-- 2. Restaurant menus (62.78 MB)
CREATE OR REPLACE TABLE zomato.bronze.menu AS
SELECT
  *,
  _metadata.file_path AS _source_file,
  current_timestamp() AS _ingested_at
FROM read_files(
  '/Volumes/zomato/bronze/raw_data/menu.csv',
  format => 'csv',
  header => true,
  inferSchema => true,
  mode => 'PERMISSIVE'
);

-- 3. Restaurants (44.57 MB)
CREATE OR REPLACE TABLE zomato.bronze.restaurant AS
SELECT
  *,
  _metadata.file_path AS _source_file,
  current_timestamp() AS _ingested_at
FROM read_files(
  '/Volumes/zomato/bronze/raw_data/restaurant.csv',
  format => 'csv',
  header => true,
  inferSchema => true,
  mode => 'PERMISSIVE'
);

-- 4. Users (10.72 MB)
-- Note: users.csv has spaces in column names (`Marital Status`, `Monthly Income`,
-- `Educational Qualifications`, `Family size`). Delta Lake rejects spaces by default,
-- so we enable Column Mapping to keep Bronze raw and rename them to snake_case in dbt Silver.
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

-- 5. Customer reviews (24.23 MB)
CREATE OR REPLACE TABLE zomato.bronze.reviews AS
SELECT
  *,
  _metadata.file_path AS _source_file,
  current_timestamp() AS _ingested_at
FROM read_files(
  '/Volumes/zomato/bronze/raw_data/reviews.csv',
  format => 'csv',
  header => true,
  inferSchema => true,
  mode => 'PERMISSIVE'
);

-- 6. Order items (910.87 MB)
CREATE OR REPLACE TABLE zomato.bronze.order_items AS
SELECT
  *,
  _metadata.file_path AS _source_file,
  current_timestamp() AS _ingested_at
FROM read_files(
  '/Volumes/zomato/bronze/raw_data/order_items.csv',
  format => 'csv',
  header => true,
  inferSchema => true,
  mode => 'PERMISSIVE'
);

-- 7. Orders (1.24 GB)
CREATE OR REPLACE TABLE zomato.bronze.orders AS
SELECT
  *,
  _metadata.file_path AS _source_file,
  current_timestamp() AS _ingested_at
FROM read_files(
  '/Volumes/zomato/bronze/raw_data/orders.csv',
  format => 'csv',
  header => true,
  inferSchema => true,
  mode => 'PERMISSIVE'
);

-- ============================================================================
-- Verification: Check tables & row counts
-- ============================================================================
SHOW TABLES IN zomato.bronze;

SELECT 'food' AS table_name, COUNT(*) AS row_count FROM zomato.bronze.food
UNION ALL
SELECT 'menu', COUNT(*) FROM zomato.bronze.menu
UNION ALL
SELECT 'restaurant', COUNT(*) FROM zomato.bronze.restaurant
UNION ALL
SELECT 'users', COUNT(*) FROM zomato.bronze.users
UNION ALL
SELECT 'reviews', COUNT(*) FROM zomato.bronze.reviews
UNION ALL
SELECT 'order_items', COUNT(*) FROM zomato.bronze.order_items
UNION ALL
SELECT 'orders', COUNT(*) FROM zomato.bronze.orders
ORDER BY row_count DESC;
