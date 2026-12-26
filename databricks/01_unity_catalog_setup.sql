-- ============================================================================
-- Day 1: Unity Catalog Setup for Zomato AI Data Engineering Project
-- Platform: Databricks Free Edition (Serverless SQL Warehouse)
-- ============================================================================
-- Run this script inside a Databricks SQL Editor worksheet or Notebook.
-- Note: On Databricks Free Edition, if creating a new catalog is restricted,
-- check your default catalog (e.g. `workspace`) with `SHOW CATALOGS;` and
-- replace `zomato` below with that catalog name.
-- ============================================================================

-- 1. Create the main project catalog (skip if using the default `workspace` catalog)
CREATE CATALOG IF NOT EXISTS zomato
COMMENT 'End-to-end Zomato AI Data Engineering project (Medallion + dbt + Gemini)';

-- 2. Switch into the catalog
USE CATALOG zomato;

-- 3. Create Medallion Architecture schemas
CREATE SCHEMA IF NOT EXISTS bronze
COMMENT 'Raw ingested Delta tables matching source files';

CREATE SCHEMA IF NOT EXISTS silver
COMMENT 'Cleaned, typed, deduplicated staging models (managed by dbt)';

CREATE SCHEMA IF NOT EXISTS gold
COMMENT 'Business-ready facts, dimensions, data marts, and AI-enriched tables';

-- 4. Create a Unity Catalog Volume for raw file uploads (replaces AWS S3 staging)
CREATE VOLUME IF NOT EXISTS bronze.raw_data
COMMENT 'Landing zone for raw Zomato CSV/JSON dataset files';

-- 5. Verify setup
SHOW SCHEMAS IN zomato;
SHOW VOLUMES IN zomato.bronze;
