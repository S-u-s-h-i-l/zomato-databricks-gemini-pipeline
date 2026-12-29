-- Gold fact table: orders (10,000,000 rows)
-- Central order-level fact table powering business marts & Day 7 Gemini Text-to-SQL.

SELECT
    order_id,
    order_timestamp,
    order_date,
    user_id,
    restaurant_id,
    restaurant_city,
    cuisine,
    items_count,
    sales_qty,
    subtotal,
    discount,
    delivery_fee,
    gst,
    sales_amount,
    currency,
    payment_method,
    order_status,
    customer_rating,
    delivery_time_min
FROM {{ ref('stg_orders') }}
