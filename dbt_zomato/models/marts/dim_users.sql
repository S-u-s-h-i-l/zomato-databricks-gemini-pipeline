-- Gold dimension: users
-- Clean user profile table with NO sensitive credentials (password excluded in Silver).

SELECT
    user_id,
    user_name,
    email,
    age,
    gender,
    marital_status,
    occupation,
    monthly_income,
    educational_qualifications,
    family_size
FROM {{ ref('stg_users') }}
