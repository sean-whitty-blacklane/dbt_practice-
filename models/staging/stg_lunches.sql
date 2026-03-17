select
    lunch_id,
    lunch_name,
    is_vegetarian::boolean as is_vegetarian,
    contains_peanuts::boolean as contains_peanuts
from {{ ref('raw_lunches') }}