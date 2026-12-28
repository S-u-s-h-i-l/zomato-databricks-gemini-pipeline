-- Silver staging model: order line items (22,998,179 rows)
-- Standardizes foreign keys (`restaurant_id`, `food_id`) across the schema.

SELECT
    order_item_id,
    order_id,
    r_id AS restaurant_id,
    TRIM(f_id) AS food_id,
    price,
    quantity,
    line_amount,
    _source_file,
    _ingested_at
FROM {{ source('bronze', 'order_items') }}
WHERE order_item_id IS NOT NULL
