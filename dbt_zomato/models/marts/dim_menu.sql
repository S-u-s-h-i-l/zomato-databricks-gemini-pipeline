-- Gold dimension: restaurant menu catalog (1,179,936 rows)
-- Maps restaurants to food items with parsed numeric prices for menu & pricing analytics.
-- Note: `menu_id` alone is NOT unique (131,361 menu_ids map to multiple food_ids within the
-- same restaurant). We generate a deterministic surrogate key `menu_entry_key` at the true
-- (menu_id, restaurant_id, food_id) grain instead of blindly dropping valid items!

SELECT
    MD5(CONCAT_WS('|', menu_id, CAST(restaurant_id AS STRING), food_id)) AS menu_entry_key,
    menu_id,
    restaurant_id,
    food_id,
    cuisine,
    price
FROM {{ ref('stg_menu') }}
