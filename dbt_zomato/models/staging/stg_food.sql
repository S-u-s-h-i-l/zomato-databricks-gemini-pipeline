-- Silver staging model: food catalog
-- Renames keys consistently and trims text fields.

SELECT
    TRIM(f_id) AS food_id,
    TRIM(item) AS food_item,
    TRIM(veg_or_non_veg) AS veg_or_non_veg,
    _source_file,
    _ingested_at
FROM {{ source('bronze', 'food') }}
WHERE f_id IS NOT NULL
