with source as (
    select * from {{ ref('raw_users') }}
)

select
    -- Rename IDs to be very specific
    user_id,
    type_id as user_type_id,
    lunch_id,
    country_code, 

    -- Clean up strings
    trim(name) as user_name,
    
    -- Standardize booleans
    is_active,

    -- Cast timestamps
    cast(created_at as date) as created_date

from source