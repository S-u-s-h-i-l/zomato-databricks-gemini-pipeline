-- ============================================================================
-- Day 3 Helper: Inspect All Bronze Table Schemas in One Query
-- ============================================================================
-- Run this in Databricks SQL Editor to get exact column names and inferred
-- data types for all 7 tables before writing dbt Silver staging models.
-- ============================================================================

SELECT
  table_name,
  column_name,
  data_type
FROM zomato.information_schema.columns
WHERE table_schema = 'bronze'
ORDER BY table_name, ordinal_position;
