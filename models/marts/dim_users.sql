WITH user_lunch_counts AS (
    SELECT 
        user_id,
        lunch_id,
        COUNT(*) as meal_count,
        -- No macro needed here! Just sum the pre-calculated column from intermediate
        SUM(gpv_gross_eur) as total_user_spend_gross
    FROM {{ ref('int_user_transactions') }} -- Pointing to INT instead of STG
    GROUP BY 1, 2
),

ranked_preferences AS (
    SELECT 
        u.user_name,
        ulc.user_id,
        l.lunch_name as favorite_meal,
        ulc.meal_count as favorite_meal_count,
        ulc.total_user_spend_gross,
        ROW_NUMBER() OVER(PARTITION BY ulc.user_id ORDER BY ulc.meal_count DESC) as rank
    FROM user_lunch_counts ulc
    JOIN {{ ref('stg_users') }} u ON ulc.user_id = u.user_id
    JOIN {{ ref('stg_lunches') }} l ON ulc.lunch_id = l.lunch_id
)

SELECT 
    user_name,
    favorite_meal,
    favorite_meal_count,
    total_user_spend_gross,
    CASE 
        WHEN favorite_meal_count > 10 THEN 'Loyalist'
        ELSE 'Variety Seeker'
    END as user_persona
FROM ranked_preferences
WHERE rank = 1