with source as (
    select * from {{ ref('raw_user_types') }}
)

select
    -- Standardizing the ID name to match our other staging models
    type_id as user_type_id,
    
    -- Cleaning up the text
    trim(type_name) as role_name,
    
    -- You could add logic here, like grouping roles into 'Internal' vs 'External'
    case 
        when type_name in ('Admin', 'Editor') then 'Staff'
        else 'Customer'
    end as user_tier

from source