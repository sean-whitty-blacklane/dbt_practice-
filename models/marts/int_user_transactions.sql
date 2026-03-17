{{
  config(
    materialized='incremental',
    unique_key='transaction_id'
  )
}}

WITH transactions AS (
    SELECT * FROM {{ ref('stg_lunch_transactions') }}
    
    {% if is_incremental() %}
      -- Only pull rows from staging that are newer than 
      -- the latest row currently in THIS intermediate table
      WHERE created_at > (SELECT MAX(created_at) FROM {{ this }})
    {% endif %}
),

users AS (
    -- Users is a small table, so we can join the whole thing every time
    SELECT user_id, country_code FROM {{ ref('stg_users') }}
)

SELECT 
    t.transaction_id,
    t.user_id,
    t.lunch_id,
    u.country_code,
    t.gpv_incl_vat AS gpv_net,
    t.created_at, -- CRITICAL: We must carry this forward for the NEXT run!
    {{ calculate_gross_revenue('t.gpv_incl_vat', 'u.country_code') }} AS gpv_gross_eur
FROM transactions t
LEFT JOIN users u ON t.user_id = u.user_id