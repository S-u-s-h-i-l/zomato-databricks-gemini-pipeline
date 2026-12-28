-- Silver staging model: users
-- 1. Renames spaced/mixed-case Bronze columns (Column Mapping) to clean snake_case.
-- 2. Intentionally EXCLUDES `password` so sensitive credentials never propagate
--    downstream into analytics marts or AI/LLM prompts.

SELECT
    user_id,
    TRIM(name) AS user_name,
    LOWER(TRIM(email)) AS email,
    Age AS age,
    TRIM(Gender) AS gender,
    TRIM(`Marital Status`) AS marital_status,
    TRIM(Occupation) AS occupation,
    TRIM(`Monthly Income`) AS monthly_income,
    TRIM(`Educational Qualifications`) AS educational_qualifications,
    `Family size` AS family_size,
    _source_file,
    _ingested_at
FROM {{ source('bronze', 'users') }}
WHERE user_id IS NOT NULL
