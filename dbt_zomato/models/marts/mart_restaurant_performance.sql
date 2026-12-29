-- Gold business mart: restaurant performance summary
-- Pre-aggregated Delta table for fast dashboards and natural-language SQL (Day 7 Gemini Text-to-SQL).

SELECT
    o.restaurant_id,
    COALESCE(r.restaurant_name, 'Unknown') AS restaurant_name,
    COALESCE(r.city, o.restaurant_city) AS city,
    COALESCE(r.cuisine, o.cuisine) AS cuisine,
    r.rating AS listed_rating,
    r.cost_for_two,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(o.sales_qty) AS total_items_sold,
    SUM(o.sales_amount) AS total_revenue,
    ROUND(AVG(o.sales_amount), 2) AS avg_order_value,
    ROUND(AVG(o.delivery_time_min), 2) AS avg_delivery_time_min,
    ROUND(AVG(o.customer_rating), 2) AS avg_customer_rating,
    MIN(o.order_date) AS first_order_date,
    MAX(o.order_date) AS last_order_date
FROM {{ ref('fct_orders') }} AS o
LEFT JOIN {{ ref('dim_restaurants') }} AS r
    ON o.restaurant_id = r.restaurant_id
GROUP BY
    o.restaurant_id,
    COALESCE(r.restaurant_name, 'Unknown'),
    COALESCE(r.city, o.restaurant_city),
    COALESCE(r.cuisine, o.cuisine),
    r.rating,
    r.cost_for_two
