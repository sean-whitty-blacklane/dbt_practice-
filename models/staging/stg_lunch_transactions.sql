{{
  config(
    materialized='incremental',
    unique_key='transaction_id'
  )
}}

with raw_data as (
    select 
        source_json::JSON as json_col 
    from {{ ref('raw_lunch_transactions') }} -- or your simulation model name
)

select
    json_col->>'$.transaction_id' as transaction_id,
    (json_col->>'$.user_id')::INT as user_id,
    (json_col->>'$.lunch_id')::INT as lunch_id,
    (json_col->>'$.gpv')::DOUBLE as gpv_incl_vat,
    (json_col->>'$.vat')::DOUBLE as vat_rate,
    -- Extract the new timestamp
    (json_col->>'$.created_at')::TIMESTAMP as created_at
from raw_data

{% if is_incremental() %}
  where (json_col->>'$.created_at')::TIMESTAMP > (select max(created_at) from {{ this }})
{% endif %}