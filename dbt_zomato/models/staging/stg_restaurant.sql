-- Silver staging model: restaurants
-- Safely converts string rating/cost columns to numeric types using TRY_CAST
-- (handles non-numeric raw values like '--' or currency symbols without crashing).

SELECT
    id AS restaurant_id,
    TRIM(name) AS restaurant_name,
    TRIM(city) AS city,
    TRY_CAST(rating AS DOUBLE) AS rating,
    TRIM(rating_count) AS rating_count_raw,
    TRY_CAST(REGEXP_REPLACE(cost, '[^0-9.]', '') AS DOUBLE) AS cost_for_two,
    TRIM(cuisine) AS cuisine,
    TRIM(lic_no) AS license_no,
    TRIM(link) AS link,
    TRIM(address) AS address,
    _source_file,
    _ingested_at
FROM {{ source('bronze', 'restaurant') }}
WHERE id IS NOT NULL
