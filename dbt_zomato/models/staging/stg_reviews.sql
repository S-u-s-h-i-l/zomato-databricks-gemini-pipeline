-- Silver staging model: customer reviews
-- Keeps clean review text for Day 6 Gemini enrichment & RAG chatbot.

SELECT
    review_id,
    order_id,
    user_id,
    restaurant_id,
    rating,
    TRIM(comment) AS comment,
    review_date,
    _source_file,
    _ingested_at
FROM {{ source('bronze', 'reviews') }}
WHERE review_id IS NOT NULL
