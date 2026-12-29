-- Gold fact table: order line items (22,998,179 rows)
-- Granular item-level sales fact table linked to fct_orders, dim_restaurants, and dim_food.

SELECT
    order_item_id,
    order_id,
    restaurant_id,
    food_id,
    price,
    quantity,
    line_amount
FROM {{ ref('stg_order_items') }}
