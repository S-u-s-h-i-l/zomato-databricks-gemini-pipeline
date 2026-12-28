-- Silver staging model: restaurant menu items
-- Safely casts string `price` to DOUBLE and standardizes foreign keys.

SELECT
    TRIM(menu_id) AS menu_id,
    r_id AS restaurant_id,
    TRIM(f_id) AS food_id,
    TRIM(cuisine) AS cuisine,
    TRY_CAST(REGEXP_REPLACE(price, '[^0-9.]', '') AS DOUBLE) AS price,
    _source_file,
    _ingested_at
FROM {{ source('bronze', 'menu') }}
WHERE menu_id IS NOT NULL
