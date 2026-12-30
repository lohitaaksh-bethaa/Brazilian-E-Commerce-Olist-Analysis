-- customer_id is new for every order. customer_unique_id is the real person.
select
    {{ clean_text('customer_id') }} as customer_id,
    {{ clean_text('customer_unique_id') }} as customer_unique_id,
    {{ clean_text('customer_city') }} as customer_city,
    {{ clean_text('customer_state') }} as customer_state
from {{ source('olist_raw', 'customers') }}
