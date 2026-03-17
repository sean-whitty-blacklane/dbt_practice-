{{ config(materialized='table') }}

WITH base AS (
    SELECT range AS id FROM range(1, 101)
),

simulated_json AS (
    SELECT 
        'TXN_' || (100 + id) AS txn_id,
        (id % 4) + 101 AS u_id, 
        (abs(hash(id)) % 3) + 1 AS l_id, 
        ROUND(10 + (id * 0.15), 2) AS price,
        -- Generate a timestamp starting from Oct 1st, 2023
        -- Adding 15 minutes for every transaction ID
        TIMESTAMP '2023-10-01 12:00:00' + INTERVAL (id * 15) MINUTE AS created_at
    FROM base
)

SELECT 
    '{"transaction_id": "' || txn_id || 
    '", "user_id": ' || u_id || 
    ', "lunch_id": ' || l_id || 
    ', "gpv": ' || price || 
    ', "vat": 0.07' ||
    ', "created_at": "' || created_at || '"}' AS source_json
FROM simulated_json