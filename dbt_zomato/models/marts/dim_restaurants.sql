-- Gold dimension: restaurants
-- Clean restaurant master table with numeric rating and cost_for_two.

SELECT
    restaurant_id,
    restaurant_name,
    city,
    rating,
    rating_count_raw,
    cost_for_two,
    cuisine,
    license_no,
    address
FROM {{ ref('stg_restaurant') }}
