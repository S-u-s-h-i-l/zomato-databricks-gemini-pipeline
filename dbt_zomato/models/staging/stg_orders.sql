-- Silver staging model: orders (10,000,000 rows)
-- Standardizes `restaurant_id` and trims categorical string columns.

SELECT
    order_id,
    order_timestamp,
    order_date,
    user_id,
    r_id AS restaurant_id,
    TRIM(restaurant_city) AS restaurant_city,
    TRIM(cuisine) AS cuisine,
    items_count,
    sales_qty,
    subtotal,
    discount,
    delivery_fee,
    gst,
    sales_amount,
    TRIM(currency) AS currency,
    TRIM(payment_method) AS payment_method,
    TRIM(order_status) AS order_status,
    customer_rating,
    delivery_time_min,
    _source_file,
    _ingested_at
FROM {{ source('bronze', 'orders') }}
WHERE order_id IS NOT NULL
