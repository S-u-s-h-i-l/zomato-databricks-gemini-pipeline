-- Gold dimension: food catalog

SELECT
    food_id,
    food_item,
    veg_or_non_veg
FROM {{ ref('stg_food') }}
