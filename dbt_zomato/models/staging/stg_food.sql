-- Silver staging model: food catalog
-- Renames keys consistently, trims text fields, and filters out 71 malformed/shifted
-- raw CSV rows where 'Veg'/'Non-veg' landed in `f_id` with NULL `item` (caught by dbt test!).

SELECT
    TRIM(f_id) AS food_id,
    TRIM(item) AS food_item,
    TRIM(veg_or_non_veg) AS veg_or_non_veg,
    _source_file,
    _ingested_at
FROM {{ source('bronze', 'food') }}
WHERE f_id IS NOT NULL
  AND item IS NOT NULL
